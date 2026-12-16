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

fn split(l: &List<i64>) -> (List<i64>, List<i64>) {
    let mut l = l;
    let mut a = List::Nil;
    let mut b = List::Nil;
    while let List::Cons(x, xs) = l {
        let a_new = List::Cons(*x, Rc::new(a));
        a = b;
        b = a_new;
        l = xs;
    }
    (a, b)
}

fn merge(l1: &List<i64>, l2: &List<i64>) -> List<i64> {
    match (l1, l2) {
        (List::Nil, _) => l2.clone(),
        (_, List::Nil) => l1.clone(),
        (List::Cons(x1, xs1), List::Cons(x2, xs2)) => {
            if x1 <= x2 {
                List::Cons(*x1, Rc::new(merge(xs1, l2)))
            } else {
                List::Cons(*x2, Rc::new(merge(l1, xs2)))
            }
        }
    }
}

fn merge_sort(l: &List<i64>) -> List<i64> {
    match l {
        List::Nil => List::Nil,
        List::Cons(_, xs) => match **xs {
            List::Nil => l.clone(),
            List::Cons(_, _) => {
                let (a, b) = split(l);
                merge(&merge_sort(&a), &merge_sort(&b))
            }
        },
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
    checksum(&merge_sort(&l), 0)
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
