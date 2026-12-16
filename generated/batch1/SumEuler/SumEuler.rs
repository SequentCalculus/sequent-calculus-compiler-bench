use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

fn from_to(m: i64, n: i64) -> List<i64> {
    if n < m {
        List::Nil
    } else {
        List::Cons(m, Rc::new(from_to(m + 1, n)))
    }
}

fn map_list(f: &impl Fn(i64) -> i64, l: &List<i64>) -> List<i64> {
    match l {
        List::Nil => List::Nil,
        List::Cons(x, xs) => List::Cons(f(*x), Rc::new(map_list(f, xs))),
    }
}

fn filter_list(p: &impl Fn(i64) -> bool, l: &List<i64>) -> List<i64> {
    match l {
        List::Nil => List::Nil,
        List::Cons(x, xs) => {
            if p(*x) {
                List::Cons(*x, Rc::new(filter_list(p, xs)))
            } else {
                filter_list(p, xs)
            }
        }
    }
}

fn length_list(l: &List<i64>) -> i64 {
    match l {
        List::Nil => 0,
        List::Cons(_, xs) => 1 + length_list(xs),
    }
}

fn sum_list(l: &List<i64>) -> i64 {
    match l {
        List::Nil => 0,
        List::Cons(x, xs) => x + sum_list(xs),
    }
}

fn hcf(x: i64, y: i64) -> i64 {
    if y == 0 { x } else { hcf(y, x % y) }
}

fn relprime(x: i64, y: i64) -> bool {
    hcf(x, y) == 1
}

fn euler(n: i64) -> i64 {
    length_list(&filter_list(&|y| relprime(n, y), &from_to(1, n - 1)))
}

fn sum_euler(n: i64) -> i64 {
    sum_list(&map_list(&|k| euler(k), &from_to(1, n)))
}

fn run(n: i64) -> i64 {
    sum_euler(n)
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
