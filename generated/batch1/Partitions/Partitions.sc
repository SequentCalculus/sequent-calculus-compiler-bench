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

def main(n: i64): i64 {
  let res: i64 = partitions(n, n);
  println_i64(res);
  0
}
