use std::rc::Rc;

type Fun = Rc<dyn Fn(i64) -> i64>;
type Church = Rc<dyn Fn(&Fun, i64) -> i64>;

fn zero() -> Church {
    Rc::new(|_f, x| x)
}

fn succ(n: Church) -> Church {
    Rc::new(move |f, x| f(n(f, x)))
}

fn add(m: Church, n: Church) -> Church {
    Rc::new(move |f, x| m(f, n(f, x)))
}

fn mul(m: Church, n: Church) -> Church {
    Rc::new(move |f, x| {
        let n = n.clone();
        let f = f.clone();
        let g: Fun = Rc::new(move |y| n(&f, y));
        m(&g, x)
    })
}

fn from_int(i: i64) -> Church {
    if i == 0 {
        zero()
    } else {
        succ(from_int(i - 1))
    }
}

fn to_int(n: Church) -> i64 {
    let f: Fun = Rc::new(|x| x + 1);
    n(&f, 0)
}

fn run_loop(i: i64, acc: i64) -> i64 {
    if i == 0 {
        acc
    } else {
        let c = from_int(i);
        run_loop(i - 1, acc + to_int(add(mul(c.clone(), c.clone()), c)))
    }
}

fn main_loop(iters: u64, n: i64) {
    let res = run_loop(n, 0);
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
