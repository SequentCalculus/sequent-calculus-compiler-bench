// Hofstadter Female and Male sequences by naive mutual recursion.
// The result is the sum over i in [0, n] of f(i) + m(i).
def f(n: i64): i64 {
  if n == 0 {
    1
  } else {
    n - m(f(n - 1))
  }
}

def m(n: i64): i64 {
  if n == 0 {
    0
  } else {
    n - f(m(n - 1))
  }
}

def sum_loop(i: i64, n: i64, acc: i64): i64 {
  if n < i {
    acc
  } else {
    sum_loop(i + 1, n, acc + (f(i) + m(i)))
  }
}

def run(n: i64): i64 {
  sum_loop(0, n, 0)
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
