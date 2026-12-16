use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

// Untyped lambda terms with de Bruijn indices.
enum Term {
    Var(i64),
    Lam(Rc<Term>),
    App(Rc<Term>, Rc<Term>),
}

// Semantic values: functions are represented by meta-level functions, stuck terms by
// neutral values whose variables are de Bruijn levels.
#[derive(Clone)]
enum Value {
    VLam(Fun),
    VNeutral(Rc<Neutral>),
}

enum Neutral {
    NVar(i64),
    NApp(Rc<Neutral>, Value),
}

type Fun = Rc<dyn Fn(Value) -> Value>;

type Env = Rc<List<Value>>;

fn nth(env: &Env, i: i64) -> Value {
    match &**env {
        List::Nil => Value::VNeutral(Rc::new(Neutral::NVar(-1))),
        List::Cons(v, vs) => {
            if i == 0 {
                v.clone()
            } else {
                nth(vs, i - 1)
            }
        }
    }
}

fn eval(t: &Rc<Term>, env: &Env) -> Value {
    match &**t {
        Term::Var(i) => nth(env, *i),
        Term::Lam(body) => {
            let body = body.clone();
            let env = env.clone();
            Value::VLam(Rc::new(move |v| {
                eval(&body, &Rc::new(List::Cons(v, env.clone())))
            }))
        }
        Term::App(f, a) => do_app(eval(f, env), eval(a, env)),
    }
}

fn do_app(f: Value, a: Value) -> Value {
    match f {
        Value::VLam(g) => g(a),
        Value::VNeutral(n) => Value::VNeutral(Rc::new(Neutral::NApp(n, a))),
    }
}

// Read a value back to a term in normal form under `depth` binders.
fn readback(depth: i64, v: Value) -> Rc<Term> {
    match v {
        Value::VLam(g) => Rc::new(Term::Lam(readback(
            depth + 1,
            g(Value::VNeutral(Rc::new(Neutral::NVar(depth)))),
        ))),
        Value::VNeutral(n) => readback_neutral(depth, &n),
    }
}

fn readback_neutral(depth: i64, n: &Neutral) -> Rc<Term> {
    match n {
        Neutral::NVar(level) => Rc::new(Term::Var((depth - level) - 1)),
        Neutral::NApp(n2, v) => Rc::new(Term::App(
            readback_neutral(depth, n2),
            readback(depth, v.clone()),
        )),
    }
}

fn normalize(t: &Rc<Term>) -> Rc<Term> {
    readback(0, eval(t, &Rc::new(List::Nil)))
}

// f (f (... (f x))) with k applications, where f = Var(1) and x = Var(0).
fn church_body(k: i64) -> Rc<Term> {
    if k == 0 {
        Rc::new(Term::Var(0))
    } else {
        Rc::new(Term::App(Rc::new(Term::Var(1)), church_body(k - 1)))
    }
}

// The Church numeral \f. \x. f^k x.
fn church(k: i64) -> Rc<Term> {
    Rc::new(Term::Lam(Rc::new(Term::Lam(church_body(k)))))
}

fn var(i: i64) -> Rc<Term> {
    Rc::new(Term::Var(i))
}

fn lam(body: Rc<Term>) -> Rc<Term> {
    Rc::new(Term::Lam(body))
}

fn app(f: Rc<Term>, a: Rc<Term>) -> Rc<Term> {
    Rc::new(Term::App(f, a))
}

// add = \m. \n. \f. \x. m f (n f x)
fn add() -> Rc<Term> {
    lam(lam(lam(lam(app(
        app(var(3), var(1)),
        app(app(var(2), var(1)), var(0)),
    )))))
}

// mul = \m. \n. \f. m (n f)
fn mul() -> Rc<Term> {
    lam(lam(lam(app(var(2), app(var(1), var(0))))))
}

// Number of applications in a term; for a Church numeral in normal form this is its value.
fn count_apps(t: &Term) -> i64 {
    match t {
        Term::Var(_) => 0,
        Term::Lam(body) => count_apps(body),
        Term::App(f, a) => 1 + count_apps(f) + count_apps(a),
    }
}

// Normalizes add (mul m n) m, which yields the numeral m * n + m.
fn compute(m: i64, n: i64) -> i64 {
    let cm = church(m);
    let cn = church(n);
    count_apps(&normalize(&app(
        app(add(), app(app(mul(), cm.clone()), cn)),
        cm,
    )))
}

fn run_loop(i: i64, n: i64, acc: i64) -> i64 {
    if i == 0 {
        acc
    } else {
        run_loop(i - 1, n, acc + compute(i, n))
    }
}

fn main_loop(iters: u64, k: i64, n: i64) {
    let res = run_loop(k, n, 0);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, k, n)
    }
}

fn main() {
    let mut args = std::env::args();
    args.next();
    let iters = args
        .next()
        .expect("Missing Argument iterations")
        .parse::<u64>()
        .expect("Iterations must be a number");
    let k = args
        .next()
        .expect("Missing Argument k")
        .parse::<i64>()
        .expect("k must be a number");
    let n = args
        .next()
        .expect("Missing Argument n")
        .parse::<i64>()
        .expect("n must be a number");
    main_loop(iters, k, n)
}
