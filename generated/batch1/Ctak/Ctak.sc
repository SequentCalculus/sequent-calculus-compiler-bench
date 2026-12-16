def ctak_aux(x: i64, y: i64, z: i64, k: cns i64): i64 {
  if y < x {
    label k2 {
      ctak_aux(
        label a { ctak_aux(x - 1, y, z, a) },
        label b { ctak_aux(y - 1, z, x, b) },
        label c { ctak_aux(z - 1, x, y, c) },
        k2)
    }
  } else {
    goto k (z)
  }
}

def ctak(x: i64, y: i64, z: i64): i64 {
  label k { ctak_aux(x, y, z, k) }
}

def main_loop(iters: i64, x: i64, y: i64, z: i64): i64 {
  let res: i64 = ctak(x, y, z);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, x, y, z)
  }
}

def main(iters: i64, x: i64, y: i64, z: i64): i64 {
  main_loop(iters, x, y, z)
}
