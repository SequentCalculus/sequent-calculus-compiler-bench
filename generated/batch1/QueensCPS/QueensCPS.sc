data List[A] { Nil, Cons(a: A, as: List[A]) }
data Bool { True, False }

// Failure continuation: resumes the search with the number of solutions found so far.
codata FailK { fail(c: i64): i64 }
// Success continuation: receives a complete placement, the count and the failure
// continuation to backtrack with.
codata SuccK { succeed(qs: List[i64], c: i64, fk: FailK): i64 }

// The queen in row `row` is safe from the queens qs placed in the previous columns,
// the first of which is `dist` columns away.
def safe(row: i64, dist: i64, qs: List[i64]): Bool {
  qs.case[i64] {
    Nil => True,
    Cons(q, rest) =>
      if q == row {
        False
      } else {
        if q == (row + dist) {
          False
        } else {
          if q == (row - dist) {
            False
          } else {
            safe(row, dist + 1, rest)
          }
        }
      }
  }
}

// Place queens in columns col..n-1.
def place(col: i64, n: i64, qs: List[i64], c: i64, sk: SuccK, fk: FailK): i64 {
  if col == n {
    sk.succeed(qs, c, fk)
  } else {
    try_rows(1, col, n, qs, c, sk, fk)
  }
}

// Try rows row..n for column col; the failure continuation of each attempt tries the next row.
def try_rows(row: i64, col: i64, n: i64, qs: List[i64], c: i64, sk: SuccK, fk: FailK): i64 {
  if n < row {
    fk.fail(c)
  } else {
    let fk2: FailK = new { fail(c2) => try_rows(row + 1, col, n, qs, c2, sk, fk) };
    safe(row, 1, qs).case {
      True => place(col + 1, n, Cons(row, qs), c, sk, fk2),
      False => fk2.fail(c)
    }
  }
}

// Adds the number of n-queens solutions to c.
def queens(n: i64, c: i64): i64 {
  place(0, n, Nil, c,
    new { succeed(qs, c2, fk) => fk.fail(c2 + 1) },
    new { fail(c2) => c2 })
}

def loop(i: i64, n: i64, acc: i64): i64 {
  if i == 0 {
    acc
  } else {
    loop(i - 1, n, queens(n, acc))
  }
}

def main_loop(iters: i64, n: i64, m: i64): i64 {
  let res: i64 = loop(m, n, 0);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, n, m)
  }
}

def main(iters: i64, n: i64, m: i64): i64 {
  main_loop(iters, n, m)
}
