data Bool { True, False }
data List[A] { Nil, Cons(a: A, as: List[A]) }
data Order { Less, More, Equal, Uncomparable }
// lattice elements: atoms (the base lattice) or sequences of elements (maps)
data Elem { Atom(a: i64), Tup(es: List[Elem]) }
data Pair { Pair(s: Elem, t: Elem) }
codata Cmp { compare(lhs: Elem, rhs: Elem): Order }
codata ElemPred { test_elem(e: Elem): Bool }
codata PairPred { test_pair(p: Pair): Bool }
data Lattice { Lattice(elems: List[Elem], cmp: Cmp) }

def eq_order(o1: Order, o2: Order): Bool {
  o1.case {
    Less => o2.case { Less => True, More => False, Equal => False, Uncomparable => False },
    More => o2.case { Less => False, More => True, Equal => False, Uncomparable => False },
    Equal => o2.case { Less => False, More => False, Equal => True, Uncomparable => False },
    Uncomparable => o2.case { Less => False, More => False, Equal => False, Uncomparable => True }
  }
}

def lex_fixed(base: Cmp, fixed: Order, lhs: List[Elem], rhs: List[Elem]): Order {
  lhs.case[Elem] {
    Nil => fixed,
    Cons(l, ls) => rhs.case[Elem] {
      Nil => Uncomparable,
      Cons(r, rs) =>
        let probe: Order = base.compare(l, r);
        eq_order(probe, Equal).case {
          True => lex_fixed(base, fixed, ls, rs),
          False => eq_order(probe, fixed).case {
            True => lex_fixed(base, fixed, ls, rs),
            False => Uncomparable
          }
        }
    }
  }
}

def lex_first(base: Cmp, lhs: List[Elem], rhs: List[Elem]): Order {
  lhs.case[Elem] {
    Nil => Equal,
    Cons(l, ls) => rhs.case[Elem] {
      Nil => Uncomparable,
      Cons(r, rs) => base.compare(l, r).case {
        Less => lex_fixed(base, Less, ls, rs),
        More => lex_fixed(base, More, ls, rs),
        Equal => lex_first(base, ls, rs),
        Uncomparable => Uncomparable
      }
    }
  }
}

// comparison of sequences, given a comparison of their components
def lexico(base: Cmp): Cmp {
  new {
    compare(lhs, rhs) => lhs.case {
      Atom(a) => Uncomparable,
      Tup(ls) => rhs.case {
        Atom(b) => Uncomparable,
        Tup(rs) => lex_first(base, ls, rs)
      }
    }
  }
}

def rev_loop(l: List[Elem], acc: List[Elem]): List[Elem] {
  l.case[Elem] {
    Nil => acc,
    Cons(x, xs) => rev_loop(xs, Cons(x, acc))
  }
}

def zulu_select_a(test: ElemPred, ac: List[Elem], lst: List[Elem]): List[Elem] {
  lst.case[Elem] {
    Nil => rev_loop(ac, Nil),
    Cons(head, tail) => test.test_elem(head).case {
      True => zulu_select_a(test, Cons(head, ac), tail),
      False => zulu_select_a(test, ac, tail)
    }
  }
}

// select the elements of a list which pass a test
def zulu_select(test: ElemPred, lst: List[Elem]): List[Elem] {
  zulu_select_a(test, Nil, lst)
}

def select_map_a(test: PairPred, ac: List[Elem], lst: List[Pair]): List[Elem] {
  lst.case[Pair] {
    Nil => rev_loop(ac, Nil),
    Cons(head, tail) => test.test_pair(head).case {
      True => head.case {
        Pair(s, t) => select_map_a(test, Cons(t, ac), tail)
      },
      False => select_map_a(test, ac, tail)
    }
  }
}

// select the pairs of a list which pass a test and take their second components
def select_map(test: PairPred, lst: List[Pair]): List[Elem] {
  select_map_a(test, Nil, lst)
}

def map_and(func: ElemPred, lst: List[Elem]): Bool {
  lst.case[Elem] {
    Nil => True,
    Cons(x, xs) => func.test_elem(x).case {
      True => map_and(func, xs),
      False => False
    }
  }
}

def lattice_elems(l: Lattice): List[Elem] {
  l.case {
    Lattice(elems, cmp) => elems
  }
}

def lattice_cmp(l: Lattice): Cmp {
  l.case {
    Lattice(elems, cmp) => cmp
  }
}

// the images allowed for new, given the partial map pas
def maps_1(source: Lattice, target: Lattice, pas: List[Pair], new_elem: Elem): List[Elem] {
  let scmp: Cmp = lattice_cmp(source);
  let tcmp: Cmp = lattice_cmp(target);
  let less: List[Elem] = select_map(new { test_pair(p) => p.case {
    Pair(s, t) => eq_order(scmp.compare(s, new_elem), Less) } }, pas);
  let more: List[Elem] = select_map(new { test_pair(p) => p.case {
    Pair(s, t) => eq_order(scmp.compare(s, new_elem), More) } }, pas);
  zulu_select(new { test_elem(t) =>
      map_and(new { test_elem(t2) => tcmp.compare(t2, t).case {
        Less => True, More => False, Equal => True, Uncomparable => False } }, less).case {
        True => map_and(new { test_elem(t2) => tcmp.compare(t2, t).case {
          Less => False, More => True, Equal => True, Uncomparable => False } }, more),
        False => False
      } },
    lattice_elems(target))
}

def snds(pas: List[Pair]): List[Elem] {
  pas.case[Pair] {
    Nil => Nil,
    Cons(p, ps) => p.case {
      Pair(s, t) => Cons(t, snds(ps))
    }
  }
}

def append_elems(l1: List[Elem], l2: List[Elem]): List[Elem] {
  l1.case[Elem] {
    Nil => l2,
    Cons(x, xs) => Cons(x, append_elems(xs, l2))
  }
}

def concat_elems(ls: List[List[Elem]]): List[Elem] {
  ls.case[List[Elem]] {
    Nil => Nil,
    Cons(l, rest) => append_elems(l, concat_elems(rest))
  }
}

// maps-rest with to-1 = (list (map cdr pas)) and to-collect = (apply append)
def maps_rest(source: Lattice, target: Lattice, pas: List[Pair], rest: List[Elem]): List[Elem] {
  rest.case[Elem] {
    Nil => Cons(Tup(snds(pas)), Nil),
    Cons(next, rest1) =>
      concat_elems(maps_rest_map(source, target, pas, next, rest1, maps_1(source, target, pas, next)))
  }
}

def maps_rest_map(source: Lattice, target: Lattice, pas: List[Pair], next: Elem, rest: List[Elem], xs: List[Elem]): List[List[Elem]] {
  xs.case[Elem] {
    Nil => Nil,
    Cons(x, xs1) =>
      Cons(maps_rest(source, target, Cons(Pair(next, x), pas), rest),
        maps_rest_map(source, target, pas, next, rest, xs1))
  }
}

// the lattice of monotone maps from source to target
def maps(source: Lattice, target: Lattice): Lattice {
  Lattice(maps_rest(source, target, Nil, lattice_elems(source)), lexico(lattice_cmp(target)))
}

def sum(l: List[i64]): i64 {
  l.case[i64] {
    Nil => 0,
    Cons(x, xs) => x + sum(xs)
  }
}

// maps-rest with to-1 = 1 and to-collect = sum
def count_rest(source: Lattice, target: Lattice, pas: List[Pair], rest: List[Elem]): i64 {
  rest.case[Elem] {
    Nil => 1,
    Cons(next, rest1) =>
      sum(count_rest_map(source, target, pas, next, rest1, maps_1(source, target, pas, next)))
  }
}

def count_rest_map(source: Lattice, target: Lattice, pas: List[Pair], next: Elem, rest: List[Elem], xs: List[Elem]): List[i64] {
  xs.case[Elem] {
    Nil => Nil,
    Cons(x, xs1) =>
      Cons(count_rest(source, target, Cons(Pair(next, x), pas), rest),
        count_rest_map(source, target, pas, next, rest, xs1))
  }
}

// the number of monotone maps from source to target
def count_maps(source: Lattice, target: Lattice): i64 {
  count_rest(source, target, Nil, lattice_elems(source))
}

def atoms(i: i64, k: i64): List[Elem] {
  if i == k {
    Nil
  } else {
    Cons(Atom(i), atoms(i + 1, k))
  }
}

// the k-element chain 0 < 1 < ... < k - 1 (the original uses k = 2: low < high)
def chain(k: i64): Lattice {
  Lattice(atoms(0, k), new {
    compare(lhs, rhs) => lhs.case {
      Atom(a) => rhs.case {
        Atom(b) =>
          if a == b {
            Equal
          } else {
            if a < b {
              Less
            } else {
              More
            }
          },
        Tup(bs) => Uncomparable
      },
      Tup(as) => Uncomparable
    }
  })
}

def run(k: i64): i64 {
  let l2: Lattice = chain(k);
  let l3: Lattice = maps(l2, l2);
  let l4: Lattice = maps(l3, l3);
  count_maps(l2, l2) + (count_maps(l3, l3) + (count_maps(l2, l3) + (count_maps(l3, l2) + count_maps(l4, l4))))
}

def main_loop(iters: i64, k: i64): i64 {
  let res: i64 = run(k);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, k)
  }
}

def main(iters: i64, k: i64): i64 {
  main_loop(iters, k)
}
