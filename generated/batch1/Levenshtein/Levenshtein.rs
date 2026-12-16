use std::rc::Rc;

// Edit distance of two sequences of length n over the alphabet 0..3 by the
// classic row-by-row DP; each row is an immutable list built from the previous one.
// Pair p in [0, k) uses the LCG seeds 42 + p and 4242 + p (the symbol drawn from
// state x is (x / 65536) % 4); the result is the sum of the k distances.
enum List {
    Nil,
    Cons(i64, Rc<List>),
}

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

fn make_seq(n: i64, x: i64) -> List {
    if n == 0 {
        List::Nil
    } else {
        let y = lcg(x);
        List::Cons((y / 65536) % 4, Rc::new(make_seq(n - 1, y)))
    }
}

fn init_row(j: i64, n: i64) -> List {
    if n < j {
        List::Nil
    } else {
        List::Cons(j, Rc::new(init_row(j + 1, n)))
    }
}

fn cost(a: i64, b: i64) -> i64 {
    if a == b { 0 } else { 1 }
}

// diag = prev[j - 1], ups = prev[j..], left = cur[j - 1]
fn row_loop(a: i64, bs: &List, diag: i64, ups: &List, left: i64) -> List {
    match bs {
        List::Nil => List::Nil,
        List::Cons(b, bs2) => match ups {
            List::Nil => List::Nil,
            List::Cons(up, ups2) => {
                let c = std::cmp::min(std::cmp::min(up + 1, left + 1), diag + cost(a, *b));
                List::Cons(c, Rc::new(row_loop(a, bs2, *up, ups2, c)))
            }
        },
    }
}

fn next_row(a: i64, bs: &List, prev: &List, i: i64) -> List {
    match prev {
        List::Nil => List::Nil,
        List::Cons(p0, ps) => List::Cons(i, Rc::new(row_loop(a, bs, *p0, ps, i))),
    }
}

fn last(l: &List) -> i64 {
    match l {
        List::Nil => -1,
        List::Cons(x, xs) => match **xs {
            List::Nil => *x,
            List::Cons(_, _) => last(xs),
        },
    }
}

fn rows(as_: &List, bs: &List, prev: List, i: i64) -> i64 {
    match as_ {
        List::Nil => last(&prev),
        List::Cons(a, as2) => {
            let next = next_row(*a, bs, &prev, i);
            rows(as2, bs, next, i + 1)
        }
    }
}

fn distance(as_: &List, bs: &List, n: i64) -> i64 {
    rows(as_, bs, init_row(0, n), 1)
}

fn pairs_loop(p: i64, k: i64, n: i64, acc: i64) -> i64 {
    if p < k {
        let as_ = make_seq(n, 42 + p);
        let bs = make_seq(n, 4242 + p);
        let d = distance(&as_, &bs, n);
        pairs_loop(p + 1, k, n, acc + d)
    } else {
        acc
    }
}

fn run(n: i64, k: i64) -> i64 {
    pairs_loop(0, k, n, 0)
}

fn main_loop(iters: u64, n: i64, k: i64) {
    let res = run(n, k);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, n, k)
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
    let k = args
        .next()
        .expect("Missing Argument k")
        .parse::<i64>()
        .expect("k must be a number");
    main_loop(iters, n, k)
}
