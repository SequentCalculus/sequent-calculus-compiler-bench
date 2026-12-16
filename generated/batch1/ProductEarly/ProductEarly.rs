use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

fn enumerate(i: i64) -> List<i64> {
    if i < 0 {
        List::Nil
    } else {
        List::Cons(i, Rc::new(enumerate(i - 1)))
    }
}

// Early exit is propagated with `?`: `Err(i)` aborts the whole product with result `i`.
fn product(xs: &List<i64>, i: i64) -> Result<i64, i64> {
    match xs {
        List::Nil => Ok(0),
        List::Cons(y, ys) => {
            if *y == 0 {
                Err(i)
            } else {
                Ok(y * product(ys, i)?)
            }
        }
    }
}

fn run_product(xs: &List<i64>, i: i64) -> i64 {
    match product(xs, i) {
        Ok(r) => r,
        Err(r) => r,
    }
}

fn run_loop(i: i64, xs: &List<i64>, acc: i64) -> i64 {
    if i == 0 {
        acc
    } else {
        run_loop(i - 1, xs, acc + run_product(xs, i))
    }
}

fn run(n: i64) -> i64 {
    let xs = enumerate(1000);
    run_loop(n, &xs, 0)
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
