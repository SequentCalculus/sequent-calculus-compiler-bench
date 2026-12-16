codata Fun { apply(x: i64): i64 }
codata Church { iter(f: Fun, x: i64): i64 }

def zero(): Church {
  new { iter(f, x) => x }
}

def succ(n: Church): Church {
  new { iter(f, x) => f.apply(n.iter(f, x)) }
}

def add(m: Church, n: Church): Church {
  new { iter(f, x) => m.iter(f, n.iter(f, x)) }
}

def mul(m: Church, n: Church): Church {
  new { iter(f, x) => m.iter(new { apply(y) => n.iter(f, y) }, x) }
}

def from_int(i: i64): Church {
  if i == 0 {
    zero()
  } else {
    succ(from_int(i - 1))
  }
}

def to_int(n: Church): i64 {
  n.iter(new { apply(x) => x + 1 }, 0)
}

def loop(i: i64, acc: i64): i64 {
  if i == 0 {
    acc
  } else {
    let c: Church = from_int(i);
    loop(i - 1, acc + to_int(add(mul(c, c), c)))
  }
}

def main_loop(iters: i64, n: i64): i64 {
  let res: i64 = loop(n, 0);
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
