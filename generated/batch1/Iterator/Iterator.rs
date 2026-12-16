type Consumer = dyn Fn(i64, i64) -> i64;

fn range(l: i64, u: i64, c: &Consumer, acc: i64) -> i64 {
    if l > u {
        acc
    } else {
        range(l + 1, u, c, c(l, acc))
    }
}

fn run(n: i64) -> i64 {
    range(0, n, &|x, acc| acc + x, 0)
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
