data List[A] { Nil, Cons(a: A, as: List[A]) }
data Heap { E, T(left: Heap, elem: i64, right: Heap) }
data Pair { MkPair(small: Heap, big: Heap) }

// Splay heap (Okasaki, Purely Functional Data Structures, Section 5.4)

def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

def make_list(n: i64, x: i64): List[i64] {
  if n == 0 {
    Nil
  } else {
    let y: i64 = lcg(x);
    Cons(y, make_list(n - 1, y))
  }
}

def partition(pivot: i64, t: Heap): Pair {
  t.case {
    E => MkPair(E, E),
    T(a, x, b) =>
      if x <= pivot {
        b.case {
          E => MkPair(t, E),
          T(b1, y, b2) =>
            if y <= pivot {
              partition(pivot, b2).case {
                MkPair(small, big) => MkPair(T(T(a, x, b1), y, small), big)
              }
            } else {
              partition(pivot, b1).case {
                MkPair(small, big) => MkPair(T(a, x, small), T(big, y, b2))
              }
            }
        }
      } else {
        a.case {
          E => MkPair(E, t),
          T(a1, y, a2) =>
            if y <= pivot {
              partition(pivot, a2).case {
                MkPair(small, big) => MkPair(T(a1, y, small), T(big, x, b))
              }
            } else {
              partition(pivot, a1).case {
                MkPair(small, big) => MkPair(small, T(big, y, T(a2, x, b)))
              }
            }
        }
      }
  }
}

def insert(x: i64, t: Heap): Heap {
  partition(x, t).case {
    MkPair(a, b) => T(a, x, b)
  }
}

def find_min(t: Heap): i64 {
  t.case {
    E => -1,
    T(a, x, b) => a.case {
      E => x,
      T(a1, y, a2) => find_min(a)
    }
  }
}

def delete_min(t: Heap): Heap {
  t.case {
    E => E,
    T(a, y, c) => a.case {
      E => c,
      T(aa, x, b) => aa.case {
        E => T(b, y, c),
        T(a1, z, a2) => T(delete_min(aa), x, T(b, y, c))
      }
    }
  }
}

def build(l: List[i64], h: Heap): Heap {
  l.case[i64] {
    Nil => h,
    Cons(x, xs) => build(xs, insert(x, h))
  }
}

// repeatedly remove the minimum, producing the sorted list
def drain(h: Heap): List[i64] {
  h.case {
    E => Nil,
    T(a, x, b) => Cons(find_min(h), drain(delete_min(h)))
  }
}

def heap_sort(l: List[i64]): List[i64] {
  drain(build(l, E))
}

def checksum(l: List[i64], acc: i64): i64 {
  l.case[i64] {
    Nil => acc,
    Cons(x, xs) => checksum(xs, ((acc * 31) + x) % 1000000007)
  }
}

def run(n: i64): i64 {
  let l: List[i64] = make_list(n, 42);
  checksum(heap_sort(l), 0)
}

def main_loop(iters: i64, n: i64): i64 {
  let res: i64 = run(n);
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
