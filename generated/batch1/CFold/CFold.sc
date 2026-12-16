data Expr { Var(n: i64), Val(v: i64), Add(e1: Expr, e2: Expr), Mul(e1: Expr, e2: Expr) }

def max(a: i64, b: i64): i64 {
  if a < b {
    b
  } else {
    a
  }
}

def mk_expr(n: i64, v: i64): Expr {
  if n == 0 {
    if v == 0 {
      Var(1)
    } else {
      Val(v)
    }
  } else {
    Add(mk_expr(n - 1, v + 1), mk_expr(n - 1, max(v - 1, 0)))
  }
}

def append_add(e0: Expr, e3: Expr): Expr {
  e0.case {
    Var(i) => Add(e0, e3),
    Val(v) => Add(e0, e3),
    Add(e1, e2) => Add(e1, append_add(e2, e3)),
    Mul(e1, e2) => Add(e0, e3)
  }
}

def append_mul(e0: Expr, e3: Expr): Expr {
  e0.case {
    Var(i) => Mul(e0, e3),
    Val(v) => Mul(e0, e3),
    Add(e1, e2) => Mul(e0, e3),
    Mul(e1, e2) => Mul(e1, append_mul(e2, e3))
  }
}

def reassoc(e: Expr): Expr {
  e.case {
    Var(i) => e,
    Val(v) => e,
    Add(e1, e2) => append_add(reassoc(e1), reassoc(e2)),
    Mul(e1, e2) => append_mul(reassoc(e1), reassoc(e2))
  }
}

// e1 = Val(a), e2 = Add(f, g), f is not a Val
def fold_add_right(a: i64, e1: Expr, e2: Expr, f: Expr, g: Expr): Expr {
  g.case {
    Var(i) => Add(e1, e2),
    Val(b) => Add(Val(a + b), f),
    Add(x, y) => Add(e1, e2),
    Mul(x, y) => Add(e1, e2)
  }
}

// e1 = Val(a)
def fold_add_val(a: i64, e1: Expr, e2: Expr): Expr {
  e2.case {
    Var(i) => Add(e1, e2),
    Val(b) => Val(a + b),
    Add(f, g) => f.case {
      Var(i) => fold_add_right(a, e1, e2, f, g),
      Val(b) => Add(Val(a + b), g),
      Add(x, y) => fold_add_right(a, e1, e2, f, g),
      Mul(x, y) => fold_add_right(a, e1, e2, f, g)
    },
    Mul(f, g) => Add(e1, e2)
  }
}

def fold_add(e1: Expr, e2: Expr): Expr {
  e1.case {
    Var(i) => Add(e1, e2),
    Val(a) => fold_add_val(a, e1, e2),
    Add(x, y) => Add(e1, e2),
    Mul(x, y) => Add(e1, e2)
  }
}

// e1 = Val(a), e2 = Mul(f, g), f is not a Val
def fold_mul_right(a: i64, e1: Expr, e2: Expr, f: Expr, g: Expr): Expr {
  g.case {
    Var(i) => Mul(e1, e2),
    Val(b) => Mul(Val(a * b), f),
    Add(x, y) => Mul(e1, e2),
    Mul(x, y) => Mul(e1, e2)
  }
}

// e1 = Val(a)
def fold_mul_val(a: i64, e1: Expr, e2: Expr): Expr {
  e2.case {
    Var(i) => Mul(e1, e2),
    Val(b) => Val(a * b),
    Add(f, g) => Mul(e1, e2),
    Mul(f, g) => f.case {
      Var(i) => fold_mul_right(a, e1, e2, f, g),
      Val(b) => Mul(Val(a * b), g),
      Add(x, y) => fold_mul_right(a, e1, e2, f, g),
      Mul(x, y) => fold_mul_right(a, e1, e2, f, g)
    }
  }
}

def fold_mul(e1: Expr, e2: Expr): Expr {
  e1.case {
    Var(i) => Mul(e1, e2),
    Val(a) => fold_mul_val(a, e1, e2),
    Add(x, y) => Mul(e1, e2),
    Mul(x, y) => Mul(e1, e2)
  }
}

def cfold(e: Expr): Expr {
  e.case {
    Var(i) => e,
    Val(v) => e,
    Add(e1, e2) => fold_add(cfold(e1), cfold(e2)),
    Mul(e1, e2) => fold_mul(cfold(e1), cfold(e2))
  }
}

def eval(e: Expr): i64 {
  e.case {
    Var(i) => 0,
    Val(v) => v,
    Add(e1, e2) => eval(e1) + eval(e2),
    Mul(e1, e2) => eval(e1) * eval(e2)
  }
}

def run(n: i64): i64 {
  let e: Expr = mk_expr(n, 1);
  eval(cfold(reassoc(e)))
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
