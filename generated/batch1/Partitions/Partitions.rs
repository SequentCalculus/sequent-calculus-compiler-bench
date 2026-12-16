fn partitions(n: i64, k: i64) -> i64 {
    if n == 0 {
        1
    } else if n < 0 {
        0
    } else if k == 0 {
        0
    } else {
        partitions(n - k, k) + partitions(n, k - 1)
    }
}

fn main_loop(iters: u64, n: i64) {
    let res = partitions(n, n);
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
