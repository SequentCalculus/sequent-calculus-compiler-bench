data Nat { Z, S(n: Nat) }

def plus(x: Nat, y: Nat): Nat {
  x.case {
    Z => y,
    S(xp) => S(plus(xp, y))
  }
}

def mul(x: Nat, y: Nat): Nat {
  y.case {
    Z => Z,
    S(yp) => plus(mul(x, yp), x)
  }
}

def exp(x: Nat, y: Nat): Nat {
  y.case {
    Z => S(Z),
    S(yp) => mul(x, exp(x, yp))
  }
}

def from_int(i: i64): Nat {
  if i < 1 {
    Z
  } else {
    S(from_int(i - 1))
  }
}

def to_int(n: Nat): i64 {
  n.case {
    Z => 0,
    S(m) => 1 + to_int(m)
  }
}

def run(n: i64): i64 {
  to_int(exp(from_int(3), from_int(n)))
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
