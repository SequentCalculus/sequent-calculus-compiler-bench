// The sum over i in [0, n) of mc91(i % 200): half of the arguments take the
// nested recursion (i % 200 <= 100), the other half return immediately.
fn mc91(n: i64) -> i64 {
    if n > 100 { n - 10 } else { mc91(mc91(n + 11)) }
}

fn sum_loop(i: i64, n: i64, acc: i64) -> i64 {
    if i < n {
        sum_loop(i + 1, n, acc + mc91(i % 200))
    } else {
        acc
    }
}

fn run(n: i64) -> i64 {
    sum_loop(0, n, 0)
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
