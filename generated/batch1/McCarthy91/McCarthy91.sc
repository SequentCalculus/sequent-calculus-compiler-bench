// The sum over i in [0, n) of mc91(i % 200): half of the arguments take the
// nested recursion (i % 200 <= 100), the other half return immediately.
def mc91(n: i64): i64 {
  if n > 100 {
    n - 10
  } else {
    mc91(mc91(n + 11))
  }
}

def sum_loop(i: i64, n: i64, acc: i64): i64 {
  if i < n {
    sum_loop(i + 1, n, acc + mc91(i % 200))
  } else {
    acc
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
