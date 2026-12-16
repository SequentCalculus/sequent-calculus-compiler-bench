data List[A] { Nil, Cons(a: A, as: List[A]) }
data Bool { True, False }
data Clause { Clause(lits: List[i64], seed: i64) }
data Formula { Formula(clauses: List[List[i64]], seed: i64) }
data Res { Sat(decisions: i64), Unsat(decisions: i64) }

def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

def has_var(c: List[i64], vr: i64): Bool {
  c.case[i64] {
    Nil => False,
    Cons(l, ls) =>
      if l == vr {
        True
      } else {
        if l == (0 - vr) {
          True
        } else {
          has_var(ls, vr)
        }
      }
  }
}

// A clause of k literals over distinct variables 1..v.
def gen_clause(x: i64, v: i64, k: i64, acc: List[i64]): Clause {
  if k == 0 {
    Clause(acc, x)
  } else {
    let x1: i64 = lcg(x);
    let vr: i64 = ((x1 / 65536) % v) + 1;
    has_var(acc, vr).case {
      True => gen_clause(x1, v, k, acc),
      False =>
        let x2: i64 = lcg(x1);
        if ((x2 / 65536) % 2) == 0 {
          gen_clause(x2, v, k - 1, Cons(vr, acc))
        } else {
          gen_clause(x2, v, k - 1, Cons(0 - vr, acc))
        }
    }
  }
}

// A random 3-SAT formula with nc clauses over v variables.
def gen_formula(x: i64, v: i64, nc: i64, acc: List[List[i64]]): Formula {
  if nc == 0 {
    Formula(acc, x)
  } else {
    gen_clause(x, v, 3, Nil).case {
      Clause(c, x2) => gen_formula(x2, v, nc - 1, Cons(c, acc))
    }
  }
}

def contains(c: List[i64], l: i64): Bool {
  c.case[i64] {
    Nil => False,
    Cons(y, ys) =>
      if y == l {
        True
      } else {
        contains(ys, l)
      }
  }
}

def remove(c: List[i64], l: i64): List[i64] {
  c.case[i64] {
    Nil => Nil,
    Cons(y, ys) =>
      if y == l {
        remove(ys, l)
      } else {
        Cons(y, remove(ys, l))
      }
  }
}

// Simplify the clause set by setting literal l to true.
def assign(cs: List[List[i64]], l: i64): List[List[i64]] {
  cs.case[List[i64]] {
    Nil => Nil,
    Cons(c, rest) => contains(c, l).case {
      True => assign(rest, l),
      False => Cons(remove(c, 0 - l), assign(rest, l))
    }
  }
}

def has_empty(cs: List[List[i64]]): Bool {
  cs.case[List[i64]] {
    Nil => False,
    Cons(c, rest) => c.case[i64] {
      Nil => True,
      Cons(l, ls) => has_empty(rest)
    }
  }
}

// The literal of the first unit clause, or 0 if there is none.
def find_unit(cs: List[List[i64]]): i64 {
  cs.case[List[i64]] {
    Nil => 0,
    Cons(c, rest) => c.case[i64] {
      Nil => find_unit(rest),
      Cons(l, ls) => ls.case[i64] {
        Nil => l,
        Cons(l2, ls2) => find_unit(rest)
      }
    }
  }
}

// DPLL with unit propagation, splitting on the first literal of the first clause;
// d counts the decisions (splits) made so far.
def dpll(cs: List[List[i64]], d: i64): Res {
  cs.case[List[i64]] {
    Nil => Sat(d),
    Cons(c, rest) => has_empty(cs).case {
      True => Unsat(d),
      False =>
        let u: i64 = find_unit(cs);
        if u == 0 {
          c.case[i64] {
            Nil => Unsat(d),
            Cons(l, ls) => dpll(assign(cs, l), d + 1).case {
              Sat(d1) => Sat(d1),
              Unsat(d1) => dpll(assign(cs, 0 - l), d1)
            }
          }
        } else {
          dpll(assign(cs, u), d)
        }
    }
  }
}

// Solve m random instances; returns sat * 1000 + (decisions % 1000).
def solve_all(i: i64, m: i64, v: i64, nc: i64, x: i64, sat: i64, d: i64): i64 {
  if i == m {
    (sat * 1000) + (d % 1000)
  } else {
    gen_formula(x, v, nc, Nil).case {
      Formula(cs, x2) => dpll(cs, d).case {
        Sat(d1) => solve_all(i + 1, m, v, nc, x2, sat + 1, d1),
        Unsat(d1) => solve_all(i + 1, m, v, nc, x2, sat, d1)
      }
    }
  }
}

def run(m: i64, v: i64): i64 {
  solve_all(0, m, v, ((426 * v) + 50) / 100, 42, 0, 0)
}

def main_loop(iters: i64, m: i64, v: i64): i64 {
  let res: i64 = run(m, v);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, m, v)
  }
}

def main(iters: i64, m: i64, v: i64): i64 {
  main_loop(iters, m, v)
}
