// Hofstadter Female and Male sequences by naive mutual recursion.
// The result is the sum over i in [0, n] of f(i) + m(i).
fn f(n: i64) -> i64 {
    if n == 0 { 1 } else { n - m(f(n - 1)) }
}

fn m(n: i64) -> i64 {
    if n == 0 { 0 } else { n - f(m(n - 1)) }
}

fn sum_loop(i: i64, n: i64, acc: i64) -> i64 {
    if n < i {
        acc
    } else {
        sum_loop(i + 1, n, acc + (f(i) + m(i)))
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
