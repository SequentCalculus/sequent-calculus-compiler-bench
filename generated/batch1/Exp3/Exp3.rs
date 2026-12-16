use std::rc::Rc;

#[derive(Clone)]
enum Nat {
    Z,
    S(Rc<Nat>),
}

fn plus(x: Nat, y: Nat) -> Nat {
    match x {
        Nat::Z => y,
        Nat::S(xp) => Nat::S(Rc::new(plus(Rc::unwrap_or_clone(xp), y))),
    }
}

fn mul(x: &Nat, y: &Nat) -> Nat {
    match y {
        Nat::Z => Nat::Z,
        Nat::S(yp) => plus(mul(x, yp), x.clone()),
    }
}

fn exp(x: &Nat, y: &Nat) -> Nat {
    match y {
        Nat::Z => Nat::S(Rc::new(Nat::Z)),
        Nat::S(yp) => mul(x, &exp(x, yp)),
    }
}

fn from_int(i: i64) -> Nat {
    if i < 1 {
        Nat::Z
    } else {
        Nat::S(Rc::new(from_int(i - 1)))
    }
}

fn to_int(n: &Nat) -> i64 {
    match n {
        Nat::Z => 0,
        Nat::S(m) => 1 + to_int(m),
    }
}

fn run(n: i64) -> i64 {
    to_int(&exp(&from_int(3), &from_int(n)))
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
