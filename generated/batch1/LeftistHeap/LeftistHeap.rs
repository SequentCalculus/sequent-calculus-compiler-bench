use std::rc::Rc;

// Leftist heap (Okasaki, Purely Functional Data Structures, Section 3.1)

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

enum Heap {
    E,
    T(i64, i64, Box<Heap>, Box<Heap>),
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

fn rank(h: &Heap) -> i64 {
    match h {
        E => 0,
        T(r, _, _, _) => *r,
    }
}

fn make_t(x: i64, a: Heap, b: Heap) -> Heap {
    if rank(&a) >= rank(&b) {
        T(rank(&b) + 1, x, Box::new(a), Box::new(b))
    } else {
        T(rank(&a) + 1, x, Box::new(b), Box::new(a))
    }
}

fn merge(h1: Heap, h2: Heap) -> Heap {
    match (h1, h2) {
        (E, h2) => h2,
        (h1, E) => h1,
        (T(r1, x, a1, b1), T(r2, y, a2, b2)) => {
            if x <= y {
                make_t(x, *a1, merge(*b1, T(r2, y, a2, b2)))
            } else {
                make_t(y, *a2, merge(T(r1, x, a1, b1), *b2))
            }
        }
    }
}

fn insert(x: i64, h: Heap) -> Heap {
    merge(T(1, x, Box::new(E), Box::new(E)), h)
}

fn find_min(h: &Heap) -> i64 {
    match h {
        E => -1,
        T(_, x, _, _) => *x,
    }
}

fn delete_min(h: Heap) -> Heap {
    match h {
        E => E,
        T(_, _, a, b) => merge(*a, *b),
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
