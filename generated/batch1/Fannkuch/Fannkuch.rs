use std::rc::Rc;

#[derive(Clone)]
enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

enum Step {
    Done,
    More(List<i64>, List<i64>),
}

fn range(i: i64, n: i64) -> List<i64> {
    if n < i {
        List::Nil
    } else {
        List::Cons(i, Rc::new(range(i + 1, n)))
    }
}

fn append_list(l1: List<i64>, l2: List<i64>) -> List<i64> {
    match l1 {
        List::Nil => l2,
        List::Cons(x, xs) => List::Cons(x, Rc::new(append_list(Rc::unwrap_or_clone(xs), l2))),
    }
}

// Reverse the first h elements of l (acc collects them reversed).
fn rev_prefix(l: List<i64>, h: i64, acc: List<i64>) -> List<i64> {
    if h == 0 {
        append_list(acc, l)
    } else {
        match l {
            List::Nil => acc,
            List::Cons(x, xs) => {
                rev_prefix(Rc::unwrap_or_clone(xs), h - 1, List::Cons(x, Rc::new(acc)))
            }
        }
    }
}

fn count_flips(perm: List<i64>, acc: i64) -> i64 {
    match perm {
        List::Nil => acc,
        List::Cons(h, t) => {
            if h == 1 {
                acc
            } else {
                count_flips(rev_prefix(List::Cons(h, t), h, List::Nil), acc + 1)
            }
        }
    }
}

fn insert_at(l: List<i64>, j: i64, x: i64) -> List<i64> {
    if j == 0 {
        List::Cons(x, Rc::new(l))
    } else {
        match l {
            List::Nil => List::Cons(x, Rc::new(List::Nil)),
            List::Cons(y, ys) => {
                List::Cons(y, Rc::new(insert_at(Rc::unwrap_or_clone(ys), j - 1, x)))
            }
        }
    }
}

// Rotate the first m elements of perm to the left by one.
fn rotate(perm: List<i64>, m: i64) -> List<i64> {
    match perm {
        List::Nil => List::Nil,
        List::Cons(x, xs) => insert_at(Rc::unwrap_or_clone(xs), m - 1, x),
    }
}

// Counters for the indices i..r-1 are reset to (index + 1), in front of rest.
fn reset_counts(i: i64, r: i64, rest: List<i64>) -> List<i64> {
    if i == r {
        rest
    } else {
        List::Cons(i + 1, Rc::new(reset_counts(i + 1, r, rest)))
    }
}

// Next permutation, as in the reference program; counts holds the counters for indices r..n-1.
fn next_perm(perm: List<i64>, r: i64, counts: List<i64>) -> Step {
    match counts {
        List::Nil => Step::Done,
        List::Cons(c, cs) => {
            let p = rotate(perm, r + 1);
            if 1 < c {
                Step::More(p, reset_counts(1, r, List::Cons(c - 1, cs)))
            } else {
                next_perm(p, r + 1, Rc::unwrap_or_clone(cs))
            }
        }
    }
}

fn fannkuch(perm: List<i64>, counts: List<i64>, sign: i64, checksum: i64, maxflips: i64) -> i64 {
    let flips = count_flips(perm.clone(), 0);
    let cs = checksum + (sign * flips);
    let mf = std::cmp::max(maxflips, flips);
    match next_perm(perm, 1, counts) {
        Step::Done => (cs * 100) + mf,
        Step::More(p, c) => fannkuch(p, c, -sign, cs, mf),
    }
}

fn run(n: i64) -> i64 {
    fannkuch(range(1, n), range(2, n), 1, 0, 0)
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
