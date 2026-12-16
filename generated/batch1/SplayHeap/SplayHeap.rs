use std::rc::Rc;

// Splay heap (Okasaki, Purely Functional Data Structures, Section 5.4)

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

enum Heap {
    E,
    T(Box<Heap>, i64, Box<Heap>),
}

use Heap::*;

fn t(a: Heap, x: i64, b: Heap) -> Heap {
    T(Box::new(a), x, Box::new(b))
}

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

fn partition(pivot: i64, h: Heap) -> (Heap, Heap) {
    match h {
        E => (E, E),
        T(a, x, b) => {
            if x <= pivot {
                match *b {
                    E => (T(a, x, b), E),
                    T(b1, y, b2) => {
                        if y <= pivot {
                            let (small, big) = partition(pivot, *b2);
                            (t(T(a, x, b1), y, small), big)
                        } else {
                            let (small, big) = partition(pivot, *b1);
                            (t(*a, x, small), t(big, y, *b2))
                        }
                    }
                }
            } else {
                match *a {
                    E => (E, T(a, x, b)),
                    T(a1, y, a2) => {
                        if y <= pivot {
                            let (small, big) = partition(pivot, *a2);
                            (t(*a1, y, small), t(big, x, *b))
                        } else {
                            let (small, big) = partition(pivot, *a1);
                            (small, t(big, y, t(*a2, x, *b)))
                        }
                    }
                }
            }
        }
    }
}

fn insert(x: i64, h: Heap) -> Heap {
    let (a, b) = partition(x, h);
    t(a, x, b)
}

fn find_min(h: &Heap) -> i64 {
    match h {
        E => -1,
        T(a, x, _) => match **a {
            E => *x,
            T(_, _, _) => find_min(a),
        },
    }
}

fn delete_min(h: Heap) -> Heap {
    match h {
        E => E,
        T(a, y, c) => match *a {
            E => *c,
            T(aa, x, b) => match *aa {
                E => T(b, y, c),
                aa => t(delete_min(aa), x, t(*b, y, *c)),
            },
        },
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
