data List[A] { Nil, Cons(a: A, as: List[A]) }
data Heap { E, T(rank: i64, elem: i64, left: Heap, right: Heap) }

// Leftist heap (Okasaki, Purely Functional Data Structures, Section 3.1)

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

def rank(h: Heap): i64 {
  h.case {
    E => 0,
    T(r, x, a, b) => r
  }
}

def make_t(x: i64, a: Heap, b: Heap): Heap {
  if rank(a) >= rank(b) {
    T(rank(b) + 1, x, a, b)
  } else {
    T(rank(a) + 1, x, b, a)
  }
}

def merge(h1: Heap, h2: Heap): Heap {
  h1.case {
    E => h2,
    T(r1, x, a1, b1) => h2.case {
      E => h1,
      T(r2, y, a2, b2) =>
        if x <= y {
          make_t(x, a1, merge(b1, h2))
        } else {
          make_t(y, a2, merge(h1, b2))
        }
    }
  }
}

def insert(x: i64, h: Heap): Heap {
  merge(T(1, x, E, E), h)
}

def find_min(h: Heap): i64 {
  h.case {
    E => -1,
    T(r, x, a, b) => x
  }
}

def delete_min(h: Heap): Heap {
  h.case {
    E => E,
    T(r, x, a, b) => merge(a, b)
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
    T(r, x, a, b) => Cons(find_min(h), drain(delete_min(h)))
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
