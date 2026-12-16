data List[A] { Nil, Cons(a: A, as: List[A]) }
data Pair { Pair(l1: List[i64], l2: List[i64]) }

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

def split(l: List[i64], a: List[i64], b: List[i64]): Pair {
  l.case[i64] {
    Nil => Pair(a, b),
    Cons(x, xs) => split(xs, b, Cons(x, a))
  }
}

def merge(l1: List[i64], l2: List[i64]): List[i64] {
  l1.case[i64] {
    Nil => l2,
    Cons(x1, xs1) => l2.case[i64] {
      Nil => l1,
      Cons(x2, xs2) =>
        if x1 <= x2 {
          Cons(x1, merge(xs1, l2))
        } else {
          Cons(x2, merge(l1, xs2))
        }
    }
  }
}

def merge_sort(l: List[i64]): List[i64] {
  l.case[i64] {
    Nil => Nil,
    Cons(x, xs) => xs.case[i64] {
      Nil => l,
      Cons(y, ys) =>
        let p: Pair = split(l, Nil, Nil);
        p.case {
          Pair(a, b) => merge(merge_sort(a), merge_sort(b))
        }
    }
  }
}

def checksum(l: List[i64], acc: i64): i64 {
  l.case[i64] {
    Nil => acc,
    Cons(x, xs) => checksum(xs, ((acc * 31) + x) % 1000000007)
  }
}

def run(n: i64): i64 {
  let l: List[i64] = make_list(n, 42);
  checksum(merge_sort(l), 0)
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
