// Chain length counts the terms including n and the final 1 (so len(1) = 1).
fn chain_length(n: i64) -> i64 {
    if n == 1 {
        1
    } else if n % 2 == 0 {
        1 + chain_length(n / 2)
    } else {
        1 + chain_length(3 * n + 1)
    }
}

fn search(i: i64, n: i64, best_start: i64, best_len: i64) -> i64 {
    if i < n {
        let len = chain_length(i);
        if best_len < len {
            search(i + 1, n, i, len)
        } else {
            search(i + 1, n, best_start, best_len)
        }
    } else {
        best_start * 1000 + best_len
    }
}

fn run(n: i64) -> i64 {
    search(1, n, 1, 1)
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
