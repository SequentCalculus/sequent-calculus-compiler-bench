data List[A] { Nil, Cons(a: A, as: List[A]) }

def enumerate(i: i64): List[i64] {
  if i < 0 {
    Nil
  } else {
    Cons(i, enumerate(i - 1))
  }
}

def product(xs: List[i64], i: i64, k: cns i64): i64 {
  xs.case[i64] {
    Nil => 0,
    Cons(y, ys) =>
      if y == 0 {
        goto k (i)
      } else {
        y * product(ys, i, k)
      }
  }
}

def run_product(xs: List[i64], i: i64): i64 {
  label k { product(xs, i, k) }
}

def loop(i: i64, xs: List[i64], acc: i64): i64 {
  if i == 0 {
    acc
  } else {
    loop(i - 1, xs, acc + run_product(xs, i))
  }
}

def run(n: i64): i64 {
  let xs: List[i64] = enumerate(1000);
  loop(n, xs, 0)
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
