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

fn main() {
    let mut args = std::env::args();
    args.next();
    let n = args
        .next()
        .expect("Missing Argument n")
        .parse::<i64>()
        .expect("n must be a number");
    let res = partitions(n, n);
    println!("{res}");
}
