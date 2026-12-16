// Deterministic Miller-Rabin with the bases 2, 3, 5, 7 (correct below 3215031751).
// Counts the primes in [1000000000 - n, 1000000000). All moduli stay below 2^30,
// so every product in powmod and squarings stays below 2^60.
fn powmod(b: i64, e: i64, m: i64) -> i64 {
    if e == 0 {
        1
    } else {
        let h = powmod((b * b) % m, e / 2, m);
        if e % 2 == 1 { (b * h) % m } else { h }
    }
}

fn odd_part(d: i64) -> i64 {
    if d % 2 == 0 { odd_part(d / 2) } else { d }
}

fn two_exponent(d: i64) -> i64 {
    if d % 2 == 0 {
        1 + two_exponent(d / 2)
    } else {
        0
    }
}

// x != n - 1; square up to s more times looking for n - 1
fn squarings(x: i64, s: i64, n: i64) -> bool {
    if s == 0 {
        false
    } else {
        let y = (x * x) % n;
        if y == n - 1 {
            true
        } else {
            squarings(y, s - 1, n)
        }
    }
}

// n - 1 = d * 2^s with d odd
fn witness_ok(a: i64, d: i64, s: i64, n: i64) -> bool {
    let b = a % n;
    if b == 0 {
        true
    } else {
        let x = powmod(b, d, n);
        if x == 1 || x == n - 1 {
            true
        } else {
            squarings(x, s - 1, n)
        }
    }
}

fn is_prime(n: i64) -> bool {
    if n < 2 {
        false
    } else if n < 4 {
        true
    } else if n % 2 == 0 {
        false
    } else {
        let d = odd_part(n - 1);
        let s = two_exponent(n - 1);
        witness_ok(2, d, s, n)
            && witness_ok(3, d, s, n)
            && witness_ok(5, d, s, n)
            && witness_ok(7, d, s, n)
    }
}

fn count_loop(i: i64, hi: i64, acc: i64) -> i64 {
    if i < hi {
        count_loop(i + 1, hi, if is_prime(i) { acc + 1 } else { acc })
    } else {
        acc
    }
}

fn run(n: i64) -> i64 {
    let hi = 1000000000;
    count_loop(hi - n, hi, 0)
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
