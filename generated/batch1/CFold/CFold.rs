use std::rc::Rc;

enum Expr {
    Var(i64),
    Val(i64),
    Add(Rc<Expr>, Rc<Expr>),
    Mul(Rc<Expr>, Rc<Expr>),
}

fn mk_expr(n: i64, v: i64) -> Rc<Expr> {
    if n == 0 {
        if v == 0 {
            Rc::new(Expr::Var(1))
        } else {
            Rc::new(Expr::Val(v))
        }
    } else {
        Rc::new(Expr::Add(
            mk_expr(n - 1, v + 1),
            mk_expr(n - 1, std::cmp::max(v - 1, 0)),
        ))
    }
}

fn append_add(e0: Rc<Expr>, e3: Rc<Expr>) -> Rc<Expr> {
    match &*e0 {
        Expr::Add(e1, e2) => Rc::new(Expr::Add(e1.clone(), append_add(e2.clone(), e3))),
        _ => Rc::new(Expr::Add(e0, e3)),
    }
}

fn append_mul(e0: Rc<Expr>, e3: Rc<Expr>) -> Rc<Expr> {
    match &*e0 {
        Expr::Mul(e1, e2) => Rc::new(Expr::Mul(e1.clone(), append_mul(e2.clone(), e3))),
        _ => Rc::new(Expr::Mul(e0, e3)),
    }
}

fn reassoc(e: Rc<Expr>) -> Rc<Expr> {
    match &*e {
        Expr::Add(e1, e2) => append_add(reassoc(e1.clone()), reassoc(e2.clone())),
        Expr::Mul(e1, e2) => append_mul(reassoc(e1.clone()), reassoc(e2.clone())),
        _ => e,
    }
}

fn cfold(e: Rc<Expr>) -> Rc<Expr> {
    match &*e {
        Expr::Add(e1, e2) => {
            let e1f = cfold(e1.clone());
            let e2f = cfold(e2.clone());
            if let Expr::Val(a) = *e1f {
                match &*e2f {
                    Expr::Val(b) => return Rc::new(Expr::Val(a + b)),
                    Expr::Add(f, g) => match (&**f, &**g) {
                        (Expr::Val(b), _) => {
                            return Rc::new(Expr::Add(Rc::new(Expr::Val(a + b)), g.clone()));
                        }
                        (_, Expr::Val(b)) => {
                            return Rc::new(Expr::Add(Rc::new(Expr::Val(a + b)), f.clone()));
                        }
                        _ => {}
                    },
                    _ => {}
                }
            }
            Rc::new(Expr::Add(e1f, e2f))
        }
        Expr::Mul(e1, e2) => {
            let e1f = cfold(e1.clone());
            let e2f = cfold(e2.clone());
            if let Expr::Val(a) = *e1f {
                match &*e2f {
                    Expr::Val(b) => return Rc::new(Expr::Val(a * b)),
                    Expr::Mul(f, g) => match (&**f, &**g) {
                        (Expr::Val(b), _) => {
                            return Rc::new(Expr::Mul(Rc::new(Expr::Val(a * b)), g.clone()));
                        }
                        (_, Expr::Val(b)) => {
                            return Rc::new(Expr::Mul(Rc::new(Expr::Val(a * b)), f.clone()));
                        }
                        _ => {}
                    },
                    _ => {}
                }
            }
            Rc::new(Expr::Mul(e1f, e2f))
        }
        _ => e,
    }
}

fn eval(e: &Expr) -> i64 {
    match e {
        Expr::Var(_) => 0,
        Expr::Val(v) => *v,
        Expr::Add(e1, e2) => eval(e1) + eval(e2),
        Expr::Mul(e1, e2) => eval(e1) * eval(e2),
    }
}

fn run(n: i64) -> i64 {
    let e = mk_expr(n, 1);
    eval(&cfold(reassoc(e)))
}

fn main_loop(iters: u64, n: i64) {
    let res = run(n);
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
