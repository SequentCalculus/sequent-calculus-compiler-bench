data List[A] { Nil, Cons(a: A, as: List[A]) }

// A small lambda calculus with integers; variables are de Bruijn indices.
// Fix(body) is the recursive function `fix self. \x. body`: inside body, Var(0) is the
// argument x and Var(1) is the function itself.
data Expr {
  Lit(n: i64),
  Var(i: i64),
  Lam(body: Expr),
  App(f: Expr, a: Expr),
  Add(a: Expr, b: Expr),
  Sub(a: Expr, b: Expr),
  IfZero(c: Expr, t: Expr, e: Expr),
  Fix(body: Expr)
}

// Values; closures pair a body with its environment, a list of values.
data Value { IntV(n: i64), Clo(body: Expr, env: List[Value]), FixClo(body: Expr, env: List[Value]) }

def nth(env: List[Value], i: i64): Value {
  env.case[Value] {
    Nil => IntV(0),
    Cons(v, vs) =>
      if i == 0 {
        v
      } else {
        nth(vs, i - 1)
      }
  }
}

def as_int(v: Value): i64 {
  v.case {
    IntV(n) => n,
    Clo(body, env) => 0,
    FixClo(body, env) => 0
  }
}

def eval(e: Expr, env: List[Value]): Value {
  e.case {
    Lit(n) => IntV(n),
    Var(i) => nth(env, i),
    Lam(body) => Clo(body, env),
    App(f, a) => apply(eval(f, env), eval(a, env)),
    Add(a, b) => IntV(as_int(eval(a, env)) + as_int(eval(b, env))),
    Sub(a, b) => IntV(as_int(eval(a, env)) - as_int(eval(b, env))),
    IfZero(c, t, el) =>
      if as_int(eval(c, env)) == 0 {
        eval(t, env)
      } else {
        eval(el, env)
      },
    Fix(body) => FixClo(body, env)
  }
}

def apply(f: Value, v: Value): Value {
  f.case {
    IntV(n) => IntV(0),
    Clo(body, env) => eval(body, Cons(v, env)),
    FixClo(body, env) => eval(body, Cons(v, Cons(f, env)))
  }
}

// fix fib. \x. if x == 0 then 0 else if x - 1 == 0 then 1 else fib (x - 1) + fib (x - 2)
def fib(): Expr {
  Fix(
    IfZero(Var(0),
      Lit(0),
      IfZero(Sub(Var(0), Lit(1)),
        Lit(1),
        Add(App(Var(1), Sub(Var(0), Lit(1))), App(Var(1), Sub(Var(0), Lit(2)))))))
}

// (\fib. fib n) fib
def program(n: i64): Expr {
  App(Lam(App(Var(0), Lit(n))), fib())
}

def main_loop(iters: i64, n: i64): i64 {
  let res: i64 = as_int(eval(program(n), Nil));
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
