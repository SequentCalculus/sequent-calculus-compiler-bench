struct Pair(i64, i64);

// A state monad over an i64 state.
type State = Box<dyn Fn(i64) -> Pair>;
type Kont = Box<dyn Fn(i64) -> State>;

fn ret(v: i64) -> State {
    Box::new(move |s| Pair(v, s))
}

fn bind(m: State, f: Kont) -> State {
    Box::new(move |s| {
        let Pair(v, s2) = m(s);
        f(v)(s2)
    })
}

fn get() -> State {
    Box::new(|s| Pair(s, s))
}

fn put(x: i64) -> State {
    Box::new(move |_s| Pair(0, x))
}

// for i = 1..n: get s; put ((s * 31) + i) % 1000000007
fn state_loop(i: i64, n: i64) -> State {
    if i > n {
        ret(0)
    } else {
        bind(
            get(),
            Box::new(move |s| {
                bind(
                    put(((s * 31) + i) % 1000000007),
                    Box::new(move |_u| state_loop(i + 1, n)),
                )
            }),
        )
    }
}

fn run_loop(n: i64) -> i64 {
    let Pair(_v, s) = state_loop(1, n)(0);
    s
}

fn main_loop(iters: u64, n: i64) {
    let res = run_loop(n);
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
