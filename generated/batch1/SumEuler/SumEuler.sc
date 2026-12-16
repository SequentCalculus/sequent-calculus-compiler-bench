data List[A] { Nil, Cons(a: A, as: List[A]) }
data Bool { True, False }
codata Fun { apply(x: i64): i64 }
codata Pred { test(x: i64): Bool }

def from_to(m: i64, n: i64): List[i64] {
  if n < m {
    Nil
  } else {
    Cons(m, from_to(m + 1, n))
  }
}

def map_list(f: Fun, l: List[i64]): List[i64] {
  l.case[i64] {
    Nil => Nil,
    Cons(x, xs) => Cons(f.apply(x), map_list(f, xs))
  }
}

def filter_list(p: Pred, l: List[i64]): List[i64] {
  l.case[i64] {
    Nil => Nil,
    Cons(x, xs) =>
      p.test(x).case {
        True => Cons(x, filter_list(p, xs)),
        False => filter_list(p, xs)
      }
  }
}

def length_list(l: List[i64]): i64 {
  l.case[i64] {
    Nil => 0,
    Cons(x, xs) => 1 + length_list(xs)
  }
}

def sum_list(l: List[i64]): i64 {
  l.case[i64] {
    Nil => 0,
    Cons(x, xs) => x + sum_list(xs)
  }
}

def hcf(x: i64, y: i64): i64 {
  if y == 0 {
    x
  } else {
    hcf(y, x % y)
  }
}

def relprime(x: i64, y: i64): Bool {
  if hcf(x, y) == 1 {
    True
  } else {
    False
  }
}

def euler(n: i64): i64 {
  length_list(filter_list(new { test(y) => relprime(n, y) }, from_to(1, n - 1)))
}

def sum_euler(n: i64): i64 {
  sum_list(map_list(new { apply(k) => euler(k) }, from_to(1, n)))
}

def run(n: i64): i64 {
  sum_euler(n)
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
