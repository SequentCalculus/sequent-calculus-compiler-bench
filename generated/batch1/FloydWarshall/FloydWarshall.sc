data List[A] { Nil, Cons(a: A, as: List[A]) }

// All-pairs shortest paths on an n-node graph stored as a list of rows.
// The pairs (i, j) in row-major order consume the successive LCG states
// x_1, x_2, ... (x_0 = 42); with r = x / 65536 the weight of (i, j) is
//   0 if i == j, else ((r / 10) % 100) + 1 if r % 10 < 3, else INF (no edge).
// Step k rebuilds the whole matrix as d[i][j] = min(d[i][j], d[i][k] + d[k][j]).
// The result is the sum of all finite distances modulo 1000000007.
def inf(): i64 {
  1000000000
}

def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

def skip(k: i64, x: i64): i64 {
  if k == 0 {
    x
  } else {
    skip(k - 1, lcg(x))
  }
}

def weight(i: i64, j: i64, r: i64): i64 {
  if i == j {
    0
  } else {
    if (r % 10) < 3 {
      ((r / 10) % 100) + 1
    } else {
      inf()
    }
  }
}

def make_row(i: i64, j: i64, n: i64, x: i64): List[i64] {
  if j < n {
    let y: i64 = lcg(x);
    Cons(weight(i, j, y / 65536), make_row(i, j + 1, n, y))
  } else {
    Nil
  }
}

def make_rows(i: i64, n: i64, x: i64): List[List[i64]] {
  if i < n {
    Cons(make_row(i, 0, n, x), make_rows(i + 1, n, skip(n, x)))
  } else {
    Nil
  }
}

def min(a: i64, b: i64): i64 {
  if a < b {
    a
  } else {
    b
  }
}

def nth(l: List[i64], k: i64): i64 {
  l.case[i64] {
    Nil => -1,
    Cons(x, xs) =>
      if k == 0 {
        x
      } else {
        nth(xs, k - 1)
      }
  }
}

def nth_row(m: List[List[i64]], k: i64): List[i64] {
  m.case[List[i64]] {
    Nil => Nil,
    Cons(row, rows) =>
      if k == 0 {
        row
      } else {
        nth_row(rows, k - 1)
      }
  }
}

// zip row i with row k
def relax_row(row: List[i64], dik: i64, rowk: List[i64]): List[i64] {
  row.case[i64] {
    Nil => Nil,
    Cons(dij, rest) => rowk.case[i64] {
      Nil => Nil,
      Cons(dkj, rowk2) => Cons(min(dij, dik + dkj), relax_row(rest, dik, rowk2))
    }
  }
}

// map over the rows; d[i][k] is column k of row i
def relax_rows(m: List[List[i64]], rowk: List[i64], k: i64): List[List[i64]] {
  m.case[List[i64]] {
    Nil => Nil,
    Cons(row, rows) => Cons(relax_row(row, nth(row, k), rowk), relax_rows(rows, rowk, k))
  }
}

def fw_loop(k: i64, n: i64, m: List[List[i64]]): List[List[i64]] {
  if k < n {
    fw_loop(k + 1, n, relax_rows(m, nth_row(m, k), k))
  } else {
    m
  }
}

def sum_row(row: List[i64], acc: i64): i64 {
  row.case[i64] {
    Nil => acc,
    Cons(d, rest) =>
      if d < inf() {
        sum_row(rest, (acc + d) % 1000000007)
      } else {
        sum_row(rest, acc)
      }
  }
}

def sum_rows(m: List[List[i64]], acc: i64): i64 {
  m.case[List[i64]] {
    Nil => acc,
    Cons(row, rows) => sum_rows(rows, sum_row(row, acc))
  }
}

def run(n: i64): i64 {
  let m: List[List[i64]] = make_rows(0, n, 42);
  sum_rows(fw_loop(0, n, m), 0)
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
