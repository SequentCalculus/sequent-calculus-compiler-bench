// First-order Robinson unification with occurs check.
// Substitutions are triangular association lists (newest binding first).
// Pair k (mode k % 4): 0: (t, sigma(t)), 1: (sigma(t), t), 2: like 0 but sigma also binds
// variable k % 6 to F(0, [V(k % 6)]) (mostly fails by occurs check), 3: two independent terms.
// Result: (number of successful unifications) * 1000 + (sum of sizes of the unified terms) % 1000.
data Bool { True, False }
data List[A] { Nil, Cons(a: A, as: List[A]) }
data Term { V(x: i64), F(f: i64, args: List[Term]) }
data Binding { Bind(v: i64, t: Term) }
data Result { Failed, Unified(s: List[Binding]) }
data GenTerm { GenTerm(t: Term, seed: i64) }
data GenArgs { GenArgs(ts: List[Term], seed: i64) }
data GenSubst { GenSubst(s: List[Binding], seed: i64) }
data Pair { Pair(a: Term, b: Term, seed: i64) }

def num_vars(): i64 {
  6
}

def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

// random term of depth at most d with variables off .. off + num_vars() - 1
def gen_term(d: i64, off: i64, s: i64): GenTerm {
  let s1: i64 = lcg(s);
  let h: i64 = s1 / 65536;
  if d == 0 {
    gen_leaf(off, h, s1)
  } else {
    if (h % 4) == 0 {
      gen_leaf(off, h, s1)
    } else {
      gen_args(1 + ((h / 4) % 3), d - 1, off, s1).case {
        GenArgs(ts, s2) => GenTerm(F((h / 12) % 4, ts), s2)
      }
    }
  }
}

def gen_leaf(off: i64, h: i64, s: i64): GenTerm {
  if ((h / 4) % 2) == 0 {
    GenTerm(V(off + ((h / 8) % num_vars())), s)
  } else {
    GenTerm(F(4 + ((h / 8) % 3), Nil), s)
  }
}

def gen_args(n: i64, d: i64, off: i64, s: i64): GenArgs {
  if n == 0 {
    GenArgs(Nil, s)
  } else {
    gen_term(d, off, s).case {
      GenTerm(t, s1) => gen_args(n - 1, d, off, s1).case {
        GenArgs(ts, s2) => GenArgs(Cons(t, ts), s2)
      }
    }
  }
}

// bindings for variables v .. num_vars() - 1 to small terms over the variables num_vars() .. 2 * num_vars() - 1
def gen_subst(v: i64, s: i64): GenSubst {
  if v == num_vars() {
    GenSubst(Nil, s)
  } else {
    let s1: i64 = lcg(s);
    let h: i64 = s1 / 65536;
    if (h % 3) == 0 {
      gen_subst(v + 1, s1)
    } else {
      gen_term(2, num_vars(), s1).case {
        GenTerm(t, s2) => gen_subst(v + 1, s2).case {
          GenSubst(rest, s3) => GenSubst(Cons(Bind(v, t), rest), s3)
        }
      }
    }
  }
}

// one-step application of a (non-triangular) substitution
def apply_subst(s: List[Binding], t: Term): Term {
  t.case {
    V(x) => lookup_apply(s, x, t),
    F(f, args) => F(f, apply_list(s, args))
  }
}

def lookup_apply(s: List[Binding], x: i64, t: Term): Term {
  s.case[Binding] {
    Nil => t,
    Cons(b, rest) => b.case {
      Bind(y, u) => if x == y { u } else { lookup_apply(rest, x, t) }
    }
  }
}

def apply_list(s: List[Binding], ts: List[Term]): List[Term] {
  ts.case[Term] {
    Nil => Nil,
    Cons(t, rest) => Cons(apply_subst(s, t), apply_list(s, rest))
  }
}

// follow variable bindings until an unbound variable or a function term
def walk(s: List[Binding], t: Term): Term {
  t.case {
    V(x) => walk_var(s, s, x, t),
    F(f, args) => t
  }
}

def walk_var(s: List[Binding], cur: List[Binding], x: i64, t: Term): Term {
  cur.case[Binding] {
    Nil => t,
    Cons(b, rest) => b.case {
      Bind(y, u) => if x == y { walk(s, u) } else { walk_var(s, rest, x, t) }
    }
  }
}

def occurs(s: List[Binding], x: i64, t: Term): Bool {
  walk(s, t).case {
    V(y) => if x == y { True } else { False },
    F(f, args) => occurs_list(s, x, args)
  }
}

def occurs_list(s: List[Binding], x: i64, ts: List[Term]): Bool {
  ts.case[Term] {
    Nil => False,
    Cons(t, rest) => occurs(s, x, t).case {
      True => True,
      False => occurs_list(s, x, rest)
    }
  }
}

def bind_var(s: List[Binding], x: i64, t: Term): Result {
  occurs(s, x, t).case {
    True => Failed,
    False => Unified(Cons(Bind(x, t), s))
  }
}

def unify(s: List[Binding], a: Term, b: Term): Result {
  let wa: Term = walk(s, a);
  let wb: Term = walk(s, b);
  wa.case {
    V(x) => wb.case {
      V(y) => if x == y { Unified(s) } else { Unified(Cons(Bind(x, wb), s)) },
      F(g, bs) => bind_var(s, x, wb)
    },
    F(f, as) => wb.case {
      V(y) => bind_var(s, y, wa),
      F(g, bs) => if f == g { unify_list(s, as, bs) } else { Failed }
    }
  }
}

def unify_list(s: List[Binding], as: List[Term], bs: List[Term]): Result {
  as.case[Term] {
    Nil => bs.case[Term] {
      Nil => Unified(s),
      Cons(b, brest) => Failed
    },
    Cons(a, arest) => bs.case[Term] {
      Nil => Failed,
      Cons(b, brest) => unify(s, a, b).case {
        Failed => Failed,
        Unified(s1) => unify_list(s1, arest, brest)
      }
    }
  }
}

// fully apply a triangular substitution
def resolve(s: List[Binding], t: Term): Term {
  walk(s, t).case {
    V(x) => V(x),
    F(f, args) => F(f, resolve_list(s, args))
  }
}

def resolve_list(s: List[Binding], ts: List[Term]): List[Term] {
  ts.case[Term] {
    Nil => Nil,
    Cons(t, rest) => Cons(resolve(s, t), resolve_list(s, rest))
  }
}

def size(t: Term): i64 {
  t.case {
    V(x) => 1,
    F(f, args) => 1 + size_list(args)
  }
}

def size_list(ts: List[Term]): i64 {
  ts.case[Term] {
    Nil => 0,
    Cons(t, rest) => size(t) + size_list(rest)
  }
}

def make_pair(k: i64, d: i64, s: i64): Pair {
  gen_term(d, 0, s).case {
    GenTerm(t1, s1) =>
      if (k % 4) == 3 {
        gen_term(d, 0, s1).case {
          GenTerm(t2, s2) => Pair(t1, t2, s2)
        }
      } else {
        gen_subst(0, s1).case {
          GenSubst(sigma, s2) =>
            if (k % 4) == 0 {
              Pair(t1, apply_subst(sigma, t1), s2)
            } else {
              if (k % 4) == 1 {
                Pair(apply_subst(sigma, t1), t1, s2)
              } else {
                let c: i64 = k % num_vars();
                let cyclic: List[Binding] = Cons(Bind(c, F(0, Cons(V(c), Nil))), sigma);
                Pair(t1, apply_subst(cyclic, t1), s2)
              }
            }
        }
      }
  }
}

def run_loop(k: i64, m: i64, d: i64, s: i64, succ: i64, total: i64): i64 {
  if k == m {
    (succ * 1000) + (total % 1000)
  } else {
    make_pair(k, d, s).case {
      Pair(a, b, s1) => unify(Nil, a, b).case {
        Failed => run_loop(k + 1, m, d, s1, succ, total),
        Unified(mgu) => run_loop(k + 1, m, d, s1, succ + 1, (total + size(resolve(mgu, a))) % 1000000007)
      }
    }
  }
}

def run(m: i64, d: i64): i64 {
  run_loop(0, m, d, 42, 0, 0)
}

def main_loop(iters: i64, m: i64, d: i64): i64 {
  let res: i64 = run(m, d);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, m, d)
  }
}

def main(iters: i64, m: i64, d: i64): i64 {
  main_loop(iters, m, d)
}
