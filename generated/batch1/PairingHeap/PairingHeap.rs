use std::rc::Rc;

// Pairing heap (Okasaki, Purely Functional Data Structures, Section 5.5)

#[derive(Clone)]
enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

#[derive(Clone)]
enum Heap {
    E,
    T(i64, Rc<List<Heap>>),
}

use Heap::*;

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

fn make_list(n: i64, x: i64) -> List<i64> {
    if n == 0 {
        List::Nil
    } else {
        let y = lcg(x);
        List::Cons(y, Rc::new(make_list(n - 1, y)))
    }
}

fn find_min(h: &Heap) -> i64 {
    match h {
        E => -1,
        T(x, _) => *x,
    }
}

fn merge(h1: Heap, h2: Heap) -> Heap {
    match (h1, h2) {
        (E, h2) => h2,
        (h1, E) => h1,
        (T(x, hs1), T(y, hs2)) => {
            if x <= y {
                T(x, Rc::new(List::Cons(T(y, hs2), hs1)))
            } else {
                T(y, Rc::new(List::Cons(T(x, hs1), hs2)))
            }
        }
    }
}

fn insert(x: i64, h: Heap) -> Heap {
    merge(T(x, Rc::new(List::Nil)), h)
}

fn merge_pairs(hs: List<Heap>) -> Heap {
    match hs {
        List::Nil => E,
        List::Cons(h1, rest) => match Rc::unwrap_or_clone(rest) {
            List::Nil => h1,
            List::Cons(h2, hs2) => merge(merge(h1, h2), merge_pairs(Rc::unwrap_or_clone(hs2))),
        },
    }
}

fn delete_min(h: Heap) -> Heap {
    match h {
        E => E,
        T(_, hs) => merge_pairs(Rc::unwrap_or_clone(hs)),
    }
}

fn build(l: &List<i64>, h: Heap) -> Heap {
    match l {
        List::Nil => h,
        List::Cons(x, xs) => build(xs, insert(*x, h)),
    }
}

// repeatedly remove the minimum, producing the sorted list
fn drain(h: Heap) -> List<i64> {
    match h {
        E => List::Nil,
        h => List::Cons(find_min(&h), Rc::new(drain(delete_min(h)))),
    }
}

fn heap_sort(l: &List<i64>) -> List<i64> {
    drain(build(l, E))
}

fn checksum(l: &List<i64>, acc: i64) -> i64 {
    match l {
        List::Nil => acc,
        List::Cons(x, xs) => checksum(xs, ((acc * 31) + x) % 1000000007),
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
