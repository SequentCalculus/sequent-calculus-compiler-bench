use std::rc::Rc;

// Infinite streams; they are not memoized, so every `uncons` recomputes its result.
enum Cell {
    SCons(i64, Stream),
}

type Stream = Box<dyn Fn() -> Cell>;
type Fun = Rc<dyn Fn(i64) -> i64>;
type Fun2 = Rc<dyn Fn(i64, i64) -> i64>;
type Pred = Rc<dyn Fn(i64) -> bool>;

fn nats(i: i64) -> Stream {
    Box::new(move || Cell::SCons(i, nats(i + 1)))
}

fn map_stream(f: Fun, s: Stream) -> Stream {
    Box::new(move || match s() {
        Cell::SCons(x, rest) => Cell::SCons(f(x), map_stream(f.clone(), rest)),
    })
}

fn filter_cell(p: Pred, c: Cell) -> Cell {
    match c {
        Cell::SCons(x, rest) => {
            if p(x) {
                Cell::SCons(x, filter_stream(p, rest))
            } else {
                filter_cell(p, rest())
            }
        }
    }
}

fn filter_stream(p: Pred, s: Stream) -> Stream {
    Box::new(move || filter_cell(p.clone(), s()))
}

fn zip_with(f: Fun2, s1: Stream, s2: Stream) -> Stream {
    Box::new(move || match s1() {
        Cell::SCons(x, rest1) => match s2() {
            Cell::SCons(y, rest2) => Cell::SCons(f(x, y), zip_with(f.clone(), rest1, rest2)),
        },
    })
}

// Sum of the first n elements of s, modulo 1000000007.
// (A loop instead of tail recursion, since rustc does not guarantee tail calls.)
fn sum_take(n: i64, s: Stream, acc: i64) -> i64 {
    let mut n = n;
    let mut s = s;
    let mut acc = acc;
    while n != 0 {
        match s() {
            Cell::SCons(x, rest) => {
                acc = (acc + x) % 1000000007;
                s = rest;
            }
        }
        n -= 1;
    }
    acc
}

fn run(n: i64) -> i64 {
    let s1 = map_stream(Rc::new(|x| (x * x) % 1000), nats(0));
    let s2 = filter_stream(Rc::new(|x| x % 3 != 0), nats(0));
    let s3 = zip_with(Rc::new(|x, y| x + y), s1, s2);
    sum_take(n, s3, 0)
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
