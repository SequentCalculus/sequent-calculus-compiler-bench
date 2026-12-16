use std::rc::Rc;

// Binomial heap (Okasaki, Purely Functional Data Structures, Section 3.2):
// a list of binomial trees in increasing order of rank

#[derive(Clone)]
enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

#[derive(Clone)]
enum Tree {
    Node(i64, i64, Rc<List<Tree>>),
}

use List::*;
use Tree::*;

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

fn make_list(n: i64, x: i64) -> List<i64> {
    if n == 0 {
        Nil
    } else {
        let y = lcg(x);
        Cons(y, Rc::new(make_list(n - 1, y)))
    }
}

fn rev(l: List<Tree>, acc: List<Tree>) -> List<Tree> {
    match l {
        Nil => acc,
        Cons(t, ts) => rev(Rc::unwrap_or_clone(ts), Cons(t, Rc::new(acc))),
    }
}

fn rank(t: &Tree) -> i64 {
    let Node(r, _, _) = t;
    *r
}

fn root(t: &Tree) -> i64 {
    let Node(_, x, _) = t;
    *x
}

fn link(t1: Tree, t2: Tree) -> Tree {
    let Node(r, x1, c1) = t1;
    let Node(r2, x2, c2) = t2;
    if x1 <= x2 {
        Node(r + 1, x1, Rc::new(Cons(Node(r2, x2, c2), c1)))
    } else {
        Node(r + 1, x2, Rc::new(Cons(Node(r, x1, c1), c2)))
    }
}

fn ins_tree(t: Tree, ts: List<Tree>) -> List<Tree> {
    match ts {
        Nil => Cons(t, Rc::new(Nil)),
        Cons(t2, ts2) => {
            if rank(&t) < rank(&t2) {
                Cons(t, Rc::new(Cons(t2, ts2)))
            } else {
                ins_tree(link(t, t2), Rc::unwrap_or_clone(ts2))
            }
        }
    }
}

fn insert(x: i64, ts: List<Tree>) -> List<Tree> {
    ins_tree(Node(0, x, Rc::new(Nil)), ts)
}

fn merge(ts1: List<Tree>, ts2: List<Tree>) -> List<Tree> {
    match (ts1, ts2) {
        (Nil, ts2) => ts2,
        (ts1, Nil) => ts1,
        (Cons(t1, ts1r), Cons(t2, ts2r)) => {
            if rank(&t1) < rank(&t2) {
                Cons(
                    t1,
                    Rc::new(merge(Rc::unwrap_or_clone(ts1r), Cons(t2, ts2r))),
                )
            } else if rank(&t2) < rank(&t1) {
                Cons(
                    t2,
                    Rc::new(merge(Cons(t1, ts1r), Rc::unwrap_or_clone(ts2r))),
                )
            } else {
                ins_tree(
                    link(t1, t2),
                    merge(Rc::unwrap_or_clone(ts1r), Rc::unwrap_or_clone(ts2r)),
                )
            }
        }
    }
}

// the result shares the unchanged tail of `ts` (as in the book), hence Rc and clone
fn remove_min_tree(ts: &List<Tree>) -> (Tree, List<Tree>) {
    match ts {
        Nil => (Node(0, -1, Rc::new(Nil)), Nil),
        Cons(t, rest) => match &**rest {
            Nil => (t.clone(), Nil),
            Cons(_, _) => {
                let (t2, ts2) = remove_min_tree(rest);
                if root(t) <= root(&t2) {
                    (t.clone(), (**rest).clone())
                } else {
                    (t2, Cons(t.clone(), Rc::new(ts2)))
                }
            }
        },
    }
}

fn find_min(ts: &List<Tree>) -> i64 {
    let (t, _) = remove_min_tree(ts);
    root(&t)
}

fn delete_min(ts: List<Tree>) -> List<Tree> {
    let (Node(_, _, ts1), ts2) = remove_min_tree(&ts);
    drop(ts);
    merge(rev(Rc::unwrap_or_clone(ts1), Nil), ts2)
}

fn build(l: &List<i64>, h: List<Tree>) -> List<Tree> {
    match l {
        Nil => h,
        Cons(x, xs) => build(xs, insert(*x, h)),
    }
}

// repeatedly remove the minimum, producing the sorted list
fn drain(h: List<Tree>) -> List<i64> {
    match h {
        Nil => Nil,
        h => Cons(find_min(&h), Rc::new(drain(delete_min(h)))),
    }
}

fn heap_sort(l: &List<i64>) -> List<i64> {
    drain(build(l, Nil))
}

fn checksum(l: &List<i64>, acc: i64) -> i64 {
    match l {
        Nil => acc,
        Cons(x, xs) => checksum(xs, ((acc * 31) + x) % 1000000007),
    }
}

fn run(n: i64) -> i64 {
    let l = make_list(n, 42);
    checksum(&heap_sort(&l), 0)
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
