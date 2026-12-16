data List[A] { Nil, Cons(a: A, as: List[A]) }

def modulus(): i64 {
  1000000007
}

def append_zero(l: List[i64]): List[i64] {
  l.case[i64] {
    Nil => Cons(0, Nil),
    Cons(x, xs) => Cons(x, append_zero(xs))
  }
}

def zip_add(xs: List[i64], ys: List[i64]): List[i64] {
  xs.case[i64] {
    Nil => Nil,
    Cons(x, xs2) => ys.case[i64] {
      Nil => Nil,
      Cons(y, ys2) => Cons((x + y) % modulus(), zip_add(xs2, ys2))
    }
  }
}

def next_row(row: List[i64]): List[i64] {
  zip_add(Cons(0, row), append_zero(row))
}

def checksum_loop(l: List[i64], acc: i64): i64 {
  l.case[i64] {
    Nil => acc,
    Cons(x, xs) => checksum_loop(xs, ((acc * 31) + x) % modulus())
  }
}

def checksum(l: List[i64]): i64 {
  checksum_loop(l, 0)
}

def rows_loop(i: i64, n: i64, row: List[i64], acc: i64): i64 {
  let acc2: i64 = (acc + checksum(row)) % modulus();
  if i == n {
    acc2
  } else {
    rows_loop(i + 1, n, next_row(row), acc2)
  }
}

def run(n: i64): i64 {
  rows_loop(0, n, Cons(1, Nil), 0)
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
