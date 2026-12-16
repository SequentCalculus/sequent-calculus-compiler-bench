def partitions(n: i64, k: i64): i64 {
  if n == 0 {
    1
  } else {
    if n < 0 {
      0
    } else {
      if k == 0 {
        0
      } else {
        partitions(n - k, k) + partitions(n, k - 1)
      }
    }
  }
}

def main_loop(iters: i64, n: i64): i64 {
  let res: i64 = partitions(n, n);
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
