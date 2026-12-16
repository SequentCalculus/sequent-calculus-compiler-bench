codata Consumer { emit(x: i64, acc: i64): i64 }

def range(l: i64, u: i64, c: Consumer, acc: i64): i64 {
  if l > u {
    acc
  } else {
    range(l + 1, u, c, c.emit(l, acc))
  }
}

def run(n: i64): i64 {
  range(0, n, new { emit(x, acc) => acc + x }, 0)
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
