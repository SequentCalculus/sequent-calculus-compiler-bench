use std::rc::Rc;

#[derive(Clone)]
enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

fn make_list(n: i64, x: i64) -> List<i64> {
    if n == 0 {
        List::Nil
    } else {
        let y = lcg(x);
        List::Cons(y, Rc::new(make_list(n - 1, y)))
    }
}

fn partition(p: i64, l: &List<i64>) -> (List<i64>, List<i64>) {
    let mut l = l;
    let mut lo = List::Nil;
    let mut hi = List::Nil;
    while let List::Cons(x, xs) = l {
        if *x < p {
            lo = List::Cons(*x, Rc::new(lo));
        } else {
            hi = List::Cons(*x, Rc::new(hi));
        }
        l = xs;
    }
    (lo, hi)
}

fn append_list(l1: &List<i64>, l2: List<i64>) -> List<i64> {
    match l1 {
        List::Nil => l2,
        List::Cons(x, xs) => List::Cons(*x, Rc::new(append_list(xs, l2))),
    }
}

fn quick_sort(l: &List<i64>) -> List<i64> {
    match l {
        List::Nil => List::Nil,
        List::Cons(p, xs) => {
            let (lo, hi) = partition(*p, xs);
            append_list(&quick_sort(&lo), List::Cons(*p, Rc::new(quick_sort(&hi))))
        }
    }
}

fn checksum(l: &List<i64>, acc: i64) -> i64 {
    match l {
        List::Nil => acc,
        List::Cons(x, xs) => checksum(xs, ((acc * 31) + x) % 1000000007),
    }
}

fn run(n: i64) -> i64 {
    let l = make_list(n, 42);
    checksum(&quick_sort(&l), 0)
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
