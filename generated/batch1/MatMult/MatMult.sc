data List[A] { Nil, Cons(a: A, as: List[A]) }

def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

def make_row(i: i64, j: i64, n: i64): List[i64] {
  if j == n {
    Nil
  } else {
    Cons(lcg((i * n) + j) % 100, make_row(i, j + 1, n))
  }
}

def make_matrix(i: i64, n: i64): List[List[i64]] {
  if i == n {
    Nil
  } else {
    Cons(make_row(i, 0, n), make_matrix(i + 1, n))
  }
}

def heads(m: List[List[i64]]): List[i64] {
  m.case[List[i64]] {
    Nil => Nil,
    Cons(row, rows) =>
      row.case[i64] {
        Nil => heads(rows),
        Cons(x, xs) => Cons(x, heads(rows))
      }
  }
}

def tails(m: List[List[i64]]): List[List[i64]] {
  m.case[List[i64]] {
    Nil => Nil,
    Cons(row, rows) =>
      row.case[i64] {
        Nil => tails(rows),
        Cons(x, xs) => Cons(xs, tails(rows))
      }
  }
}

def transpose(m: List[List[i64]]): List[List[i64]] {
  m.case[List[i64]] {
    Nil => Nil,
    Cons(row, rows) =>
      row.case[i64] {
        Nil => Nil,
        Cons(x, xs) => Cons(heads(m), transpose(tails(m)))
      }
  }
}

def dot(xs: List[i64], ys: List[i64], acc: i64): i64 {
  xs.case[i64] {
    Nil => acc,
    Cons(x, xs2) =>
      ys.case[i64] {
        Nil => acc,
        Cons(y, ys2) => dot(xs2, ys2, acc + (x * y))
      }
  }
}

def mult_row(row: List[i64], cols: List[List[i64]]): List[i64] {
  cols.case[List[i64]] {
    Nil => Nil,
    Cons(col, cols2) => Cons(dot(row, col, 0), mult_row(row, cols2))
  }
}

def mult_rows(rows: List[List[i64]], cols: List[List[i64]]): List[List[i64]] {
  rows.case[List[i64]] {
    Nil => Nil,
    Cons(row, rows2) => Cons(mult_row(row, cols), mult_rows(rows2, cols))
  }
}

def mult(a: List[List[i64]], b: List[List[i64]]): List[List[i64]] {
  mult_rows(a, transpose(b))
}

def sum_row(row: List[i64], acc: i64): i64 {
  row.case[i64] {
    Nil => acc,
    Cons(x, xs) => sum_row(xs, (acc + x) % 1000000007)
  }
}

def sum_matrix(m: List[List[i64]], acc: i64): i64 {
  m.case[List[i64]] {
    Nil => acc,
    Cons(row, rows) => sum_matrix(rows, sum_row(row, acc))
  }
}

def run(n: i64): i64 {
  let a: List[List[i64]] = make_matrix(0, n);
  sum_matrix(mult(a, a), 0)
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
