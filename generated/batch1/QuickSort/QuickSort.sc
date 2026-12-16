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

def partition(p: i64, l: List[i64], lo: List[i64], hi: List[i64]): Pair {
  l.case[i64] {
    Nil => Pair(lo, hi),
    Cons(x, xs) =>
      if x < p {
        partition(p, xs, Cons(x, lo), hi)
      } else {
        partition(p, xs, lo, Cons(x, hi))
      }
  }
}

def append_list(l1: List[i64], l2: List[i64]): List[i64] {
  l1.case[i64] {
    Nil => l2,
    Cons(x, xs) => Cons(x, append_list(xs, l2))
  }
}

def quick_sort(l: List[i64]): List[i64] {
  l.case[i64] {
    Nil => Nil,
    Cons(p, xs) =>
      let pr: Pair = partition(p, xs, Nil, Nil);
      pr.case {
        Pair(lo, hi) => append_list(quick_sort(lo), Cons(p, quick_sort(hi)))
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
  checksum(quick_sort(l), 0)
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
