use std::rc::Rc;

#[derive(Debug, Clone)]
enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

const MODULUS: i64 = 1000000007;

fn append_zero(l: &List<i64>) -> List<i64> {
    match l {
        List::Nil => List::Cons(0, Rc::new(List::Nil)),
        List::Cons(x, xs) => List::Cons(*x, Rc::new(append_zero(xs))),
    }
}

fn zip_add(xs: &List<i64>, ys: &List<i64>) -> List<i64> {
    match xs {
        List::Nil => List::Nil,
        List::Cons(x, xs2) => match ys {
            List::Nil => List::Nil,
            List::Cons(y, ys2) => List::Cons((x + y) % MODULUS, Rc::new(zip_add(xs2, ys2))),
        },
    }
}

fn next_row(row: Rc<List<i64>>) -> List<i64> {
    let appended = append_zero(&row);
    zip_add(&List::Cons(0, row), &appended)
}

fn checksum_loop(l: &List<i64>, acc: i64) -> i64 {
    match l {
        List::Nil => acc,
        List::Cons(x, xs) => checksum_loop(xs, ((acc * 31) + x) % MODULUS),
    }
}

fn checksum(l: &List<i64>) -> i64 {
    checksum_loop(l, 0)
}

fn rows_loop(i: i64, n: i64, row: Rc<List<i64>>, acc: i64) -> i64 {
    let acc2 = (acc + checksum(&row)) % MODULUS;
    if i == n {
        acc2
    } else {
        rows_loop(i + 1, n, Rc::new(next_row(row)), acc2)
    }
}

fn run(n: i64) -> i64 {
    rows_loop(0, n, Rc::new(List::Cons(1, Rc::new(List::Nil))), 0)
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
