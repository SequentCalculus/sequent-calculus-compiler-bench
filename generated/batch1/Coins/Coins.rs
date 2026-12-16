use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

fn coins() -> Rc<List<(i64, i64)>> {
    let mut l = Rc::new(List::Nil);
    for coin in [(1, 177), (5, 122), (10, 99), (25, 88), (100, 88), (250, 55)] {
        l = Rc::new(List::Cons(coin, l));
    }
    l
}

fn pay(v: i64, cs: &Rc<List<(i64, i64)>>) -> i64 {
    if v == 0 {
        1
    } else {
        match cs.as_ref() {
            List::Nil => 0,
            List::Cons((c, q), rest) => {
                if v < *c {
                    pay(v, rest)
                } else {
                    let left = if *q == 1 {
                        pay(v - c, rest)
                    } else {
                        pay(v - c, &Rc::new(List::Cons((*c, q - 1), rest.clone())))
                    };
                    left + pay(v, rest)
                }
            }
        }
    }
}

fn run(v: i64) -> i64 {
    pay(v, &coins())
}

fn main_loop(iters: u64, v: i64) {
    let res = run(v);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, v)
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
    let v = args
        .next()
        .expect("Missing Argument v")
        .parse::<i64>()
        .expect("v must be a number");
    main_loop(iters, v)
}
