struct Read(i64, Feeder);

// A feeder returns the next character and the next feeder; at the end of the input it stops with
// `Err(s)`, carrying the sum `s` accumulated so far.
type Feeder = Box<dyn Fn(i64) -> Result<Read, i64>>;

const DOLLAR: i64 = 36;
const NEWLINE: i64 = 10;

// The input: line i (1..n) consists of i dollars followed by a newline.
// The feeder is in line i with j dollars left.
fn feeder(n: i64, i: i64, j: i64) -> Feeder {
    Box::new(move |s| {
        if i > n {
            Err(s)
        } else if j == 0 {
            Ok(Read(NEWLINE, feeder(n, i + 1, i + 1)))
        } else {
            Ok(Read(DOLLAR, feeder(n, i, j - 1)))
        }
    })
}

// `a` counts the dollars of the current line; at a newline the count is emitted into the sum `s`.
fn parse(a: i64, s: i64, f: Feeder) -> Result<i64, i64> {
    let mut a = a;
    let mut s = s;
    let mut f = f;
    loop {
        let Read(c, next) = f(s)?;
        if c == DOLLAR {
            a += 1;
        } else if c == NEWLINE {
            s += a;
            a = 0;
        } else {
            return Ok(s);
        }
        f = next;
    }
}

fn run(n: i64) -> i64 {
    match parse(0, 0, feeder(n, 1, 1)) {
        Ok(s) => s,
        Err(s) => s,
    }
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
