data List[A] { Nil, Cons(a: A, as: List[A]) }
data Heap { E, T(elem: i64, subs: List[Heap]) }

// Pairing heap (Okasaki, Purely Functional Data Structures, Section 5.5)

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

def find_min(h: Heap): i64 {
  h.case {
    E => -1,
    T(x, hs) => x
  }
}

def merge(h1: Heap, h2: Heap): Heap {
  h1.case {
    E => h2,
    T(x, hs1) => h2.case {
      E => h1,
      T(y, hs2) =>
        if x <= y {
          T(x, Cons(h2, hs1))
        } else {
          T(y, Cons(h1, hs2))
        }
    }
  }
}

def insert(x: i64, h: Heap): Heap {
  merge(T(x, Nil), h)
}

def merge_pairs(hs: List[Heap]): Heap {
  hs.case[Heap] {
    Nil => E,
    Cons(h1, rest) => rest.case[Heap] {
      Nil => h1,
      Cons(h2, hs2) => merge(merge(h1, h2), merge_pairs(hs2))
    }
  }
}

def delete_min(h: Heap): Heap {
  h.case {
    E => E,
    T(x, hs) => merge_pairs(hs)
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
    T(x, hs) => Cons(find_min(h), drain(delete_min(h)))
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
