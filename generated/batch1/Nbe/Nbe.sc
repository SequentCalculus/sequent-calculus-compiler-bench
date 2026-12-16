data List[A] { Nil, Cons(a: A, as: List[A]) }

// Untyped lambda terms with de Bruijn indices.
data Term { Var(i: i64), Lam(body: Term), App(fun: Term, arg: Term) }

// Semantic values: functions are represented by meta-level functions, stuck terms by
// neutral values whose variables are de Bruijn levels.
data Value { VLam(f: Fun), VNeutral(n: Neutral) }
data Neutral { NVar(level: i64), NApp(n: Neutral, v: Value) }
codata Fun { apply(v: Value): Value }

def nth(env: List[Value], i: i64): Value {
  env.case[Value] {
    Nil => VNeutral(NVar(-1)),
    Cons(v, vs) =>
      if i == 0 {
        v
      } else {
        nth(vs, i - 1)
      }
  }
}

def eval(t: Term, env: List[Value]): Value {
  t.case {
    Var(i) => nth(env, i),
    Lam(body) => VLam(new { apply(v) => eval(body, Cons(v, env)) }),
    App(f, a) => do_app(eval(f, env), eval(a, env))
  }
}

def do_app(f: Value, a: Value): Value {
  f.case {
    VLam(g) => g.apply(a),
    VNeutral(n) => VNeutral(NApp(n, a))
  }
}

// Read a value back to a term in normal form under `depth` binders.
def readback(depth: i64, v: Value): Term {
  v.case {
    VLam(g) => Lam(readback(depth + 1, g.apply(VNeutral(NVar(depth))))),
    VNeutral(n) => readback_neutral(depth, n)
  }
}

def readback_neutral(depth: i64, n: Neutral): Term {
  n.case {
    NVar(level) => Var((depth - level) - 1),
    NApp(n2, v) => App(readback_neutral(depth, n2), readback(depth, v))
  }
}

def normalize(t: Term): Term {
  readback(0, eval(t, Nil))
}

// f (f (... (f x))) with k applications, where f = Var(1) and x = Var(0).
def church_body(k: i64): Term {
  if k == 0 {
    Var(0)
  } else {
    App(Var(1), church_body(k - 1))
  }
}

// The Church numeral \f. \x. f^k x.
def church(k: i64): Term {
  Lam(Lam(church_body(k)))
}

// add = \m. \n. \f. \x. m f (n f x)
def add(): Term {
  Lam(Lam(Lam(Lam(App(App(Var(3), Var(1)), App(App(Var(2), Var(1)), Var(0)))))))
}

// mul = \m. \n. \f. m (n f)
def mul(): Term {
  Lam(Lam(Lam(App(Var(2), App(Var(1), Var(0))))))
}

// Number of applications in a term; for a Church numeral in normal form this is its value.
def count_apps(t: Term): i64 {
  t.case {
    Var(i) => 0,
    Lam(body) => count_apps(body),
    App(f, a) => 1 + (count_apps(f) + count_apps(a))
  }
}

// Normalizes add (mul m n) m, which yields the numeral m * n + m.
def compute(m: i64, n: i64): i64 {
  let cm: Term = church(m);
  let cn: Term = church(n);
  count_apps(normalize(App(App(add(), App(App(mul(), cm), cn)), cm)))
}

def loop(i: i64, n: i64, acc: i64): i64 {
  if i == 0 {
    acc
  } else {
    loop(i - 1, n, acc + compute(i, n))
  }
}

def main_loop(iters: i64, k: i64, n: i64): i64 {
  let res: i64 = loop(k, n, 0);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, k, n)
  }
}

def main(iters: i64, k: i64, n: i64): i64 {
  main_loop(iters, k, n)
}
