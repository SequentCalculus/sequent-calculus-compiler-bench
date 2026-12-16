use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

// A small lambda calculus with integers; variables are de Bruijn indices.
// Fix(body) is the recursive function `fix self. \x. body`: inside body, Var(0) is the
// argument x and Var(1) is the function itself.
enum Expr {
    Lit(i64),
    Var(i64),
    Lam(Rc<Expr>),
    App(Rc<Expr>, Rc<Expr>),
    Add(Rc<Expr>, Rc<Expr>),
    Sub(Rc<Expr>, Rc<Expr>),
    IfZero(Rc<Expr>, Rc<Expr>, Rc<Expr>),
    Fix(Rc<Expr>),
}

type Env = Rc<List<Value>>;

// Values; closures pair a body with its environment, a list of values.
#[derive(Clone)]
enum Value {
    IntV(i64),
    Clo(Rc<Expr>, Env),
    FixClo(Rc<Expr>, Env),
}

fn nth(env: &Env, i: i64) -> Value {
    match &**env {
        List::Nil => Value::IntV(0),
        List::Cons(v, vs) => {
            if i == 0 {
                v.clone()
            } else {
                nth(vs, i - 1)
            }
        }
    }
}

fn as_int(v: Value) -> i64 {
    match v {
        Value::IntV(n) => n,
        Value::Clo(_, _) => 0,
        Value::FixClo(_, _) => 0,
    }
}

fn eval(e: &Expr, env: &Env) -> Value {
    match e {
        Expr::Lit(n) => Value::IntV(*n),
        Expr::Var(i) => nth(env, *i),
        Expr::Lam(body) => Value::Clo(body.clone(), env.clone()),
        Expr::App(f, a) => apply(eval(f, env), eval(a, env)),
        Expr::Add(a, b) => Value::IntV(as_int(eval(a, env)) + as_int(eval(b, env))),
        Expr::Sub(a, b) => Value::IntV(as_int(eval(a, env)) - as_int(eval(b, env))),
        Expr::IfZero(c, t, el) => {
            if as_int(eval(c, env)) == 0 {
                eval(t, env)
            } else {
                eval(el, env)
            }
        }
        Expr::Fix(body) => Value::FixClo(body.clone(), env.clone()),
    }
}

fn apply(f: Value, v: Value) -> Value {
    match &f {
        Value::IntV(_) => Value::IntV(0),
        Value::Clo(body, env) => eval(body, &Rc::new(List::Cons(v, env.clone()))),
        Value::FixClo(body, env) => {
            let env2 = Rc::new(List::Cons(v, Rc::new(List::Cons(f.clone(), env.clone()))));
            eval(body, &env2)
        }
    }
}

fn lit(n: i64) -> Rc<Expr> {
    Rc::new(Expr::Lit(n))
}

fn var(i: i64) -> Rc<Expr> {
    Rc::new(Expr::Var(i))
}

// fix fib. \x. if x == 0 then 0 else if x - 1 == 0 then 1 else fib (x - 1) + fib (x - 2)
fn fib() -> Rc<Expr> {
    Rc::new(Expr::Fix(Rc::new(Expr::IfZero(
        var(0),
        lit(0),
        Rc::new(Expr::IfZero(
            Rc::new(Expr::Sub(var(0), lit(1))),
            lit(1),
            Rc::new(Expr::Add(
                Rc::new(Expr::App(var(1), Rc::new(Expr::Sub(var(0), lit(1))))),
                Rc::new(Expr::App(var(1), Rc::new(Expr::Sub(var(0), lit(2))))),
            )),
        )),
    ))))
}

// (\fib. fib n) fib
fn program(n: i64) -> Expr {
    Expr::App(
        Rc::new(Expr::Lam(Rc::new(Expr::App(var(0), lit(n))))),
        fib(),
    )
}

fn main_loop(iters: u64, n: i64) {
    let res = as_int(eval(&program(n), &Rc::new(List::Nil)));
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, n)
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
    let n = args
        .next()
        .expect("Missing Argument n")
        .parse::<i64>()
        .expect("n must be a number");
    main_loop(iters, n)
}
