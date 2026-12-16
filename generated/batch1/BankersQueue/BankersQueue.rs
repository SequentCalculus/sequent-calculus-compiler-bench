use std::rc::Rc;

#[derive(Clone)]
enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

// Okasaki's banker's queue (strict version): front list, rear list and their lengths,
// with the invariant |rear| <= |front|.
struct Queue {
    lenf: i64,
    front: List<i64>,
    lenr: i64,
    rear: List<i64>,
}

fn rev_loop(l: List<i64>, acc: List<i64>) -> List<i64> {
    match l {
        List::Nil => acc,
        List::Cons(x, xs) => rev_loop(Rc::unwrap_or_clone(xs), List::Cons(x, Rc::new(acc))),
    }
}

fn append(l1: List<i64>, l2: List<i64>) -> List<i64> {
    match l1 {
        List::Nil => l2,
        List::Cons(x, xs) => List::Cons(x, Rc::new(append(Rc::unwrap_or_clone(xs), l2))),
    }
}

fn empty() -> Queue {
    Queue {
        lenf: 0,
        front: List::Nil,
        lenr: 0,
        rear: List::Nil,
    }
}

fn check(lenf: i64, f: List<i64>, lenr: i64, r: List<i64>) -> Queue {
    if lenr <= lenf {
        Queue {
            lenf,
            front: f,
            lenr,
            rear: r,
        }
    } else {
        Queue {
            lenf: lenf + lenr,
            front: append(f, rev_loop(r, List::Nil)),
            lenr: 0,
            rear: List::Nil,
        }
    }
}

fn push(q: Queue, x: i64) -> Queue {
    check(q.lenf, q.front, q.lenr + 1, List::Cons(x, Rc::new(q.rear)))
}

fn pop(q: Queue) -> (i64, Queue) {
    match q.front {
        List::Nil => (-1, empty()),
        List::Cons(x, xs) => (
            x,
            check(q.lenf - 1, Rc::unwrap_or_clone(xs), q.lenr, q.rear),
        ),
    }
}

fn length(q: &Queue) -> i64 {
    q.lenf
}

fn drain(q: Queue, sum: i64) -> i64 {
    if length(&q) == 0 {
        sum
    } else {
        let (x, q2) = pop(q);
        drain(q2, ((sum * 31) + x) % 1000000007)
    }
}

fn run_loop(i: i64, n: i64, q: Queue, sum: i64) -> i64 {
    if n < i {
        drain(q, sum)
    } else {
        let (x, q2) = pop(push(push(q, i), i + 1));
        run_loop(i + 1, n, q2, ((sum * 31) + x) % 1000000007)
    }
}

fn run(n: i64) -> i64 {
    run_loop(1, n, empty(), 0)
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
