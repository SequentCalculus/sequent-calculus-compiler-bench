def addc(x: i64, y: i64, k: cns i64): i64 {
  if y == 0 {
    goto k (x)
  } else {
    addc(x + 1, y - 1, k)
  }
}

def fibc(x: i64, c: cns i64): i64 {
  if x == 0 {
    goto c (0)
  } else {
    if (x - 1) == 0 {
      goto c (1)
    } else {
      addc(label a { fibc(x - 1, a) }, label b { fibc(x - 2, b) }, c)
    }
  }
}

def main_loop(iters: i64, n: i64): i64 {
  let res: i64 = label k { fibc(n, k) };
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
