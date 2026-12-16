data List[A] { Nil, Cons(a: A, as: List[A]) }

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

def insert(x: i64, l: List[i64]): List[i64] {
  l.case[i64] {
    Nil => Cons(x, Nil),
    Cons(y, ys) =>
      if x <= y {
        Cons(x, l)
      } else {
        Cons(y, insert(x, ys))
      }
  }
}

def sort_loop(l: List[i64], acc: List[i64]): List[i64] {
  l.case[i64] {
    Nil => acc,
    Cons(x, xs) => sort_loop(xs, insert(x, acc))
  }
}

def insertion_sort(l: List[i64]): List[i64] {
  sort_loop(l, Nil)
}

def checksum(l: List[i64], acc: i64): i64 {
  l.case[i64] {
    Nil => acc,
    Cons(x, xs) => checksum(xs, ((acc * 31) + x) % 1000000007)
  }
}

def run(n: i64): i64 {
  let l: List[i64] = make_list(n, 42);
  checksum(insertion_sort(l), 0)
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
