data Bool { True, False }
data List[A] { Nil, Cons(a: A, as: List[A]) }
data Formula { Sym(s: i64), Not(p: Formula), Dis(p: Formula, q: Formula), Con(p: Formula, q: Formula), Imp(p: Formula, q: Formula), Eqv(p: Formula, q: Formula) }
data Clause { Clause(pos: List[i64], neg: List[i64]) }

// eliminate connectives other than not, disjunction and conjunction
def elim(f: Formula): Formula {
  f.case {
    Sym(s) => Sym(s),
    Not(p) => Not(elim(p)),
    Dis(p, q) => Dis(elim(p), elim(q)),
    Con(p, q) => Con(elim(p), elim(q)),
    Imp(p, q) => Dis(Not(elim(p)), elim(q)),
    Eqv(p, q) => Con(elim(Imp(p, q)), elim(Imp(q, p)))
  }
}

// shift negation to innermost positions
def negin(f: Formula): Formula {
  f.case {
    Sym(s) => f,
    Not(p) => p.case {
      Sym(s) => f,
      Not(p1) => negin(p1),
      Dis(p1, q1) => Con(negin(Not(p1)), negin(Not(q1))),
      Con(p1, q1) => Dis(negin(Not(p1)), negin(Not(q1))),
      Imp(p1, q1) => f,
      Eqv(p1, q1) => f
    },
    Dis(p, q) => Dis(negin(p), negin(q)),
    Con(p, q) => Con(negin(p), negin(q)),
    Imp(p, q) => f,
    Eqv(p, q) => f
  }
}

def conjunct(f: Formula): Bool {
  f.case {
    Sym(s) => False,
    Not(p) => False,
    Dis(p, q) => False,
    Con(p, q) => True,
    Imp(p, q) => False,
    Eqv(p, q) => False
  }
}

def disin_dis(p: Formula, q: Formula): Formula {
  let dp: Formula = disin(p);
  let dq: Formula = disin(q);
  conjunct(dp).case {
    True => disin(Dis(dp, dq)),
    False => conjunct(dq).case {
      True => disin(Dis(dp, dq)),
      False => Dis(dp, dq)
    }
  }
}

def disin_dis_left(p: Formula, q: Formula): Formula {
  p.case {
    Sym(s) => disin_dis(p, q),
    Not(p1) => disin_dis(p, q),
    Dis(p1, q1) => disin_dis(p, q),
    Con(p1, q1) => Con(disin(Dis(p1, q)), disin(Dis(q1, q))),
    Imp(p1, q1) => disin_dis(p, q),
    Eqv(p1, q1) => disin_dis(p, q)
  }
}

// shift disjunction within conjunction
def disin(f: Formula): Formula {
  f.case {
    Sym(s) => f,
    Not(p) => f,
    Dis(p, q) => q.case {
      Sym(s) => disin_dis_left(p, q),
      Not(q1) => disin_dis_left(p, q),
      Dis(q1, r) => disin_dis_left(p, q),
      Con(q1, r) => Con(disin(Dis(p, q1)), disin(Dis(p, r))),
      Imp(q1, r) => disin_dis_left(p, q),
      Eqv(q1, r) => disin_dis_left(p, q)
    },
    Con(p, q) => Con(disin(p), disin(q)),
    Imp(p, q) => f,
    Eqv(p, q) => f
  }
}

// split conjunctive proposition into a list of conjuncts
def split(f: Formula, a: List[Formula]): List[Formula] {
  f.case {
    Sym(s) => Cons(f, a),
    Not(p) => Cons(f, a),
    Dis(p, q) => Cons(f, a),
    Con(p, q) => split(p, split(q, a)),
    Imp(p, q) => Cons(f, a),
    Eqv(p, q) => Cons(f, a)
  }
}

// insertion of an item into an ordered list
def insert(x: i64, l: List[i64]): List[i64] {
  l.case[i64] {
    Nil => Cons(x, Nil),
    Cons(y, ys) =>
      if x < y {
        Cons(x, l)
      } else {
        if y < x {
          Cons(y, insert(x, ys))
        } else {
          l
        }
      }
  }
}

// separate positive and negative literals, eliminating duplicates
def clause_loop(f: Formula, x: Clause): Clause {
  f.case {
    Sym(s) => x.case {
      Clause(c, a) => Clause(insert(s, c), a)
    },
    Not(p) => p.case {
      Sym(s) => x.case {
        Clause(c, a) => Clause(c, insert(s, a))
      },
      Not(p1) => x,
      Dis(p1, q1) => x,
      Con(p1, q1) => x,
      Imp(p1, q1) => x,
      Eqv(p1, q1) => x
    },
    Dis(p, q) => clause_loop(p, clause_loop(q, x)),
    Con(p, q) => x,
    Imp(p, q) => x,
    Eqv(p, q) => x
  }
}

def clause(f: Formula): Clause {
  clause_loop(f, Clause(Nil, Nil))
}

def elem(x: i64, l: List[i64]): Bool {
  l.case[i64] {
    Nil => False,
    Cons(y, ys) =>
      if x == y {
        True
      } else {
        elem(x, ys)
      }
  }
}

def any_elem(c: List[i64], a: List[i64]): Bool {
  c.case[i64] {
    Nil => False,
    Cons(x, xs) => elem(x, a).case {
      True => True,
      False => any_elem(xs, a)
    }
  }
}

// remove clauses that are tautologies
def tautclause(cl: Clause): Bool {
  cl.case {
    Clause(c, a) => any_elem(c, a)
  }
}

// lexicographic comparison of literal lists: -1, 0 or 1
def compare_list(l1: List[i64], l2: List[i64]): i64 {
  l1.case[i64] {
    Nil => l2.case[i64] {
      Nil => 0,
      Cons(y, ys) => -1
    },
    Cons(x, xs) => l2.case[i64] {
      Nil => 1,
      Cons(y, ys) =>
        if x < y {
          -1
        } else {
          if y < x {
            1
          } else {
            compare_list(xs, ys)
          }
        }
    }
  }
}

def compare_clause(cl1: Clause, cl2: Clause): i64 {
  cl1.case {
    Clause(c1, a1) => cl2.case {
      Clause(c2, a2) =>
        let r: i64 = compare_list(c1, c2);
        if r == 0 {
          compare_list(a1, a2)
        } else {
          r
        }
    }
  }
}

def insert_clause(x: Clause, l: List[Clause]): List[Clause] {
  l.case[Clause] {
    Nil => Cons(x, Nil),
    Cons(y, ys) =>
      let r: i64 = compare_clause(x, y);
      if r < 0 {
        Cons(x, l)
      } else {
        if r > 0 {
          Cons(y, insert_clause(x, ys))
        } else {
          l
        }
      }
  }
}

// form unique clausal axioms excluding tautologies
def unicl(a: List[Formula]): List[Clause] {
  a.case[Formula] {
    Nil => Nil,
    Cons(p, ps) =>
      let x: List[Clause] = unicl(ps);
      let cp: Clause = clause(p);
      tautclause(cp).case {
        True => x,
        False => insert_clause(cp, x)
      }
  }
}

def clauses(f: Formula): List[Clause] {
  unicl(split(disin(negin(elim(f))), Nil))
}

def sum_list(l: List[i64]): i64 {
  l.case[i64] {
    Nil => 0,
    Cons(x, xs) => x + sum_list(xs)
  }
}

// number of clauses plus the sum of all their literals
def check(cs: List[Clause]): i64 {
  cs.case[Clause] {
    Nil => 0,
    Cons(cl, rest) => cl.case {
      Clause(c, a) => (1 + (sum_list(c) + sum_list(a))) + check(rest)
    }
  }
}

// (a = a = a) as parsed by NoFib's clausify: a = (a = a)
def eqv3(v: i64): Formula {
  Eqv(Sym(v), Eqv(Sym(v), Sym(v)))
}

// (a = a = a) = (a = a = a) = (a = a = a)
def formula(v: i64): Formula {
  Eqv(eqv3(v), Eqv(eqv3(v), eqv3(v)))
}

def loop(i: i64, acc: i64): i64 {
  if i == 0 {
    acc
  } else {
    loop(i - 1, acc + check(clauses(formula(i))))
  }
}

def main_loop(iters: i64, n: i64): i64 {
  let res: i64 = loop(n, 0);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, n)
  }
}

def main(iters: i64, n: i64): i64 {
  main_loop(iters, n)
}
