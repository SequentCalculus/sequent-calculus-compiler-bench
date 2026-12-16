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

fn insert(x: i64, l: &Rc<List<i64>>) -> Rc<List<i64>> {
    match &**l {
        List::Nil => Rc::new(List::Cons(x, l.clone())),
        List::Cons(y, ys) => {
            if x <= *y {
                Rc::new(List::Cons(x, l.clone()))
            } else {
                Rc::new(List::Cons(*y, insert(x, ys)))
            }
        }
    }
}

fn sort_loop(l: &List<i64>, acc: Rc<List<i64>>) -> Rc<List<i64>> {
    match l {
        List::Nil => acc,
        List::Cons(x, xs) => {
            let new_acc = insert(*x, &acc);
            drop(acc);
            sort_loop(xs, new_acc)
        }
    }
}

fn insertion_sort(l: &List<i64>) -> Rc<List<i64>> {
    sort_loop(l, Rc::new(List::Nil))
}

fn checksum(l: &List<i64>, acc: i64) -> i64 {
    match l {
        List::Nil => acc,
        List::Cons(x, xs) => checksum(xs, ((acc * 31) + x) % 1000000007),
    }
}

fn run(n: i64) -> i64 {
    let l = make_list(n, 42);
    checksum(&insertion_sort(&l), 0)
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
