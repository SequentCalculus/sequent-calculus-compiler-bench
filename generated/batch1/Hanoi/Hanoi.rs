use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

#[derive(Clone, Copy)]
struct Move {
    from: i64,
    to: i64,
}

// Moves for transferring n disks from peg `from` to peg `to`, prepended to `acc`.
fn hanoi(n: i64, from: i64, to: i64, via: i64, acc: List<Move>) -> List<Move> {
    if n == 0 {
        acc
    } else {
        hanoi(
            n - 1,
            from,
            via,
            to,
            List::Cons(Move { from, to }, Rc::new(hanoi(n - 1, via, to, from, acc))),
        )
    }
}

fn len_loop(l: &List<Move>, acc: i64) -> i64 {
    match l {
        List::Nil => acc,
        List::Cons(_, ms) => len_loop(ms, acc + 1),
    }
}

fn checksum(l: &List<Move>, acc: i64) -> i64 {
    match l {
        List::Nil => acc,
        List::Cons(m, ms) => checksum(ms, ((acc * 31) + ((m.from * 3) + m.to)) % 1000000007),
    }
}

fn run(n: i64) -> i64 {
    let moves = hanoi(n, 1, 3, 2, List::Nil);
    len_loop(&moves, 0) + checksum(&moves, 0)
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
