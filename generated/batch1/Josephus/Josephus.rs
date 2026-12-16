use std::rc::Rc;

#[derive(Clone)]
enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

// Functional queue: front list and reversed rear list.
struct Queue {
    front: List<i64>,
    rear: List<i64>,
}

fn rev_loop(l: List<i64>, acc: List<i64>) -> List<i64> {
    match l {
        List::Nil => acc,
        List::Cons(x, xs) => rev_loop(Rc::unwrap_or_clone(xs), List::Cons(x, Rc::new(acc))),
    }
}

fn push(q: Queue, x: i64) -> Queue {
    Queue {
        front: q.front,
        rear: List::Cons(x, Rc::new(q.rear)),
    }
}

fn pop(q: Queue) -> (i64, Queue) {
    match q.front {
        List::Nil => match rev_loop(q.rear, List::Nil) {
            List::Nil => (
                -1,
                Queue {
                    front: List::Nil,
                    rear: List::Nil,
                },
            ),
            List::Cons(x, xs) => (
                x,
                Queue {
                    front: Rc::unwrap_or_clone(xs),
                    rear: List::Nil,
                },
            ),
        },
        List::Cons(x, xs) => (
            x,
            Queue {
                front: Rc::unwrap_or_clone(xs),
                rear: q.rear,
            },
        ),
    }
}

fn range(i: i64, n: i64) -> List<i64> {
    if n < i {
        List::Nil
    } else {
        List::Cons(i, Rc::new(range(i + 1, n)))
    }
}

// Move the first i people to the back of the queue.
fn rotate(q: Queue, i: i64) -> Queue {
    if i == 0 {
        q
    } else {
        let (x, q2) = pop(q);
        rotate(push(q2, x), i - 1)
    }
}

// Eliminate every k-th person from a queue of `size` people; returns the survivor.
fn survivor(q: Queue, size: i64, k: i64) -> i64 {
    if size == 1 {
        let (x, _) = pop(q);
        x
    } else {
        let (_, q2) = pop(rotate(q, k - 1));
        survivor(q2, size - 1, k)
    }
}

// Sum of the survivors for k = 2..kmax.
fn sum_survivors(n: i64, k: i64, kmax: i64, acc: i64) -> i64 {
    if kmax < k {
        acc
    } else {
        let q = Queue {
            front: range(1, n),
            rear: List::Nil,
        };
        sum_survivors(n, k + 1, kmax, acc + survivor(q, n, k))
    }
}

fn run(n: i64, kmax: i64) -> i64 {
    sum_survivors(n, 2, kmax, 0)
}

fn main_loop(iters: u64, n: i64, kmax: i64) {
    let res = run(n, kmax);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, n, kmax)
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
    let kmax = args
        .next()
        .expect("Missing Argument kmax")
        .parse::<i64>()
        .expect("kmax must be a number");
    main_loop(iters, n, kmax)
}
