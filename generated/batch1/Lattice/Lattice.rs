use std::rc::Rc;

#[derive(Clone, Copy, PartialEq)]
enum Order {
    Less,
    More,
    Equal,
    Uncomparable,
}

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

// lattice elements: atoms (the base lattice) or sequences of elements (maps)
enum Elem {
    Atom(i64),
    Tup(Rc<List<Rc<Elem>>>),
}

struct Pair {
    s: Rc<Elem>,
    t: Rc<Elem>,
}

type Cmp = Rc<dyn Fn(&Rc<Elem>, &Rc<Elem>) -> Order>;

struct Lattice {
    elems: Rc<List<Rc<Elem>>>,
    cmp: Cmp,
}

fn nil<A>() -> Rc<List<A>> {
    Rc::new(List::Nil)
}

fn cons<A>(x: A, xs: Rc<List<A>>) -> Rc<List<A>> {
    Rc::new(List::Cons(x, xs))
}

fn lex_fixed(
    base: &Cmp,
    fixed: Order,
    lhs: &Rc<List<Rc<Elem>>>,
    rhs: &Rc<List<Rc<Elem>>>,
) -> Order {
    match (&**lhs, &**rhs) {
        (List::Nil, _) => fixed,
        (_, List::Nil) => Order::Uncomparable,
        (List::Cons(l, ls), List::Cons(r, rs)) => {
            let probe = base(l, r);
            if probe == Order::Equal || probe == fixed {
                lex_fixed(base, fixed, ls, rs)
            } else {
                Order::Uncomparable
            }
        }
    }
}

fn lex_first(base: &Cmp, lhs: &Rc<List<Rc<Elem>>>, rhs: &Rc<List<Rc<Elem>>>) -> Order {
    match (&**lhs, &**rhs) {
        (List::Nil, _) => Order::Equal,
        (_, List::Nil) => Order::Uncomparable,
        (List::Cons(l, ls), List::Cons(r, rs)) => match base(l, r) {
            Order::Less => lex_fixed(base, Order::Less, ls, rs),
            Order::More => lex_fixed(base, Order::More, ls, rs),
            Order::Equal => lex_first(base, ls, rs),
            Order::Uncomparable => Order::Uncomparable,
        },
    }
}

// comparison of sequences, given a comparison of their components
fn lexico(base: Cmp) -> Cmp {
    Rc::new(move |lhs, rhs| match (&**lhs, &**rhs) {
        (Elem::Tup(ls), Elem::Tup(rs)) => lex_first(&base, ls, rs),
        _ => Order::Uncomparable,
    })
}

fn rev_loop(l: &Rc<List<Rc<Elem>>>, acc: Rc<List<Rc<Elem>>>) -> Rc<List<Rc<Elem>>> {
    match &**l {
        List::Nil => acc,
        List::Cons(x, xs) => rev_loop(xs, cons(x.clone(), acc)),
    }
}

fn zulu_select_a(
    test: &dyn Fn(&Rc<Elem>) -> bool,
    ac: Rc<List<Rc<Elem>>>,
    lst: &Rc<List<Rc<Elem>>>,
) -> Rc<List<Rc<Elem>>> {
    match &**lst {
        List::Nil => rev_loop(&ac, nil()),
        List::Cons(head, tail) => {
            if test(head) {
                zulu_select_a(test, cons(head.clone(), ac), tail)
            } else {
                zulu_select_a(test, ac, tail)
            }
        }
    }
}

// select the elements of a list which pass a test
fn zulu_select(test: &dyn Fn(&Rc<Elem>) -> bool, lst: &Rc<List<Rc<Elem>>>) -> Rc<List<Rc<Elem>>> {
    zulu_select_a(test, nil(), lst)
}

fn select_map_a(
    test: &dyn Fn(&Pair) -> bool,
    ac: Rc<List<Rc<Elem>>>,
    lst: &Rc<List<Pair>>,
) -> Rc<List<Rc<Elem>>> {
    match &**lst {
        List::Nil => rev_loop(&ac, nil()),
        List::Cons(head, tail) => {
            if test(head) {
                select_map_a(test, cons(head.t.clone(), ac), tail)
            } else {
                select_map_a(test, ac, tail)
            }
        }
    }
}

// select the pairs of a list which pass a test and take their second components
fn select_map(test: &dyn Fn(&Pair) -> bool, lst: &Rc<List<Pair>>) -> Rc<List<Rc<Elem>>> {
    select_map_a(test, nil(), lst)
}

fn map_and(func: &dyn Fn(&Rc<Elem>) -> bool, lst: &Rc<List<Rc<Elem>>>) -> bool {
    match &**lst {
        List::Nil => true,
        List::Cons(x, xs) => {
            if func(x) {
                map_and(func, xs)
            } else {
                false
            }
        }
    }
}

// the images allowed for new, given the partial map pas
fn maps_1(
    source: &Lattice,
    target: &Lattice,
    pas: &Rc<List<Pair>>,
    new_elem: &Rc<Elem>,
) -> Rc<List<Rc<Elem>>> {
    let scmp = &source.cmp;
    let tcmp = &target.cmp;
    let less = select_map(&|p: &Pair| scmp(&p.s, new_elem) == Order::Less, pas);
    let more = select_map(&|p: &Pair| scmp(&p.s, new_elem) == Order::More, pas);
    zulu_select(
        &|t: &Rc<Elem>| {
            map_and(
                &|t2: &Rc<Elem>| matches!(tcmp(t2, t), Order::Less | Order::Equal),
                &less,
            ) && map_and(
                &|t2: &Rc<Elem>| matches!(tcmp(t2, t), Order::More | Order::Equal),
                &more,
            )
        },
        &target.elems,
    )
}

fn snds(pas: &Rc<List<Pair>>) -> Rc<List<Rc<Elem>>> {
    match &**pas {
        List::Nil => nil(),
        List::Cons(p, ps) => cons(p.t.clone(), snds(ps)),
    }
}

fn append_elems(l1: &Rc<List<Rc<Elem>>>, l2: Rc<List<Rc<Elem>>>) -> Rc<List<Rc<Elem>>> {
    match &**l1 {
        List::Nil => l2,
        List::Cons(x, xs) => cons(x.clone(), append_elems(xs, l2)),
    }
}

fn concat_elems(ls: &Rc<List<Rc<List<Rc<Elem>>>>>) -> Rc<List<Rc<Elem>>> {
    match &**ls {
        List::Nil => nil(),
        List::Cons(l, rest) => append_elems(l, concat_elems(rest)),
    }
}

// maps-rest with to-1 = (list (map cdr pas)) and to-collect = (apply append)
fn maps_rest(
    source: &Lattice,
    target: &Lattice,
    pas: &Rc<List<Pair>>,
    rest: &Rc<List<Rc<Elem>>>,
) -> Rc<List<Rc<Elem>>> {
    match &**rest {
        List::Nil => cons(Rc::new(Elem::Tup(snds(pas))), nil()),
        List::Cons(next, rest1) => concat_elems(&maps_rest_map(
            source,
            target,
            pas,
            next,
            rest1,
            &maps_1(source, target, pas, next),
        )),
    }
}

fn maps_rest_map(
    source: &Lattice,
    target: &Lattice,
    pas: &Rc<List<Pair>>,
    next: &Rc<Elem>,
    rest: &Rc<List<Rc<Elem>>>,
    xs: &Rc<List<Rc<Elem>>>,
) -> Rc<List<Rc<List<Rc<Elem>>>>> {
    match &**xs {
        List::Nil => nil(),
        List::Cons(x, xs1) => cons(
            maps_rest(
                source,
                target,
                &cons(
                    Pair {
                        s: next.clone(),
                        t: x.clone(),
                    },
                    pas.clone(),
                ),
                rest,
            ),
            maps_rest_map(source, target, pas, next, rest, xs1),
        ),
    }
}

// the lattice of monotone maps from source to target
fn maps(source: &Lattice, target: &Lattice) -> Lattice {
    Lattice {
        elems: maps_rest(source, target, &nil(), &source.elems),
        cmp: lexico(target.cmp.clone()),
    }
}

fn sum(l: &Rc<List<i64>>) -> i64 {
    match &**l {
        List::Nil => 0,
        List::Cons(x, xs) => x + sum(xs),
    }
}

// maps-rest with to-1 = 1 and to-collect = sum
fn count_rest(
    source: &Lattice,
    target: &Lattice,
    pas: &Rc<List<Pair>>,
    rest: &Rc<List<Rc<Elem>>>,
) -> i64 {
    match &**rest {
        List::Nil => 1,
        List::Cons(next, rest1) => sum(&count_rest_map(
            source,
            target,
            pas,
            next,
            rest1,
            &maps_1(source, target, pas, next),
        )),
    }
}

fn count_rest_map(
    source: &Lattice,
    target: &Lattice,
    pas: &Rc<List<Pair>>,
    next: &Rc<Elem>,
    rest: &Rc<List<Rc<Elem>>>,
    xs: &Rc<List<Rc<Elem>>>,
) -> Rc<List<i64>> {
    match &**xs {
        List::Nil => nil(),
        List::Cons(x, xs1) => cons(
            count_rest(
                source,
                target,
                &cons(
                    Pair {
                        s: next.clone(),
                        t: x.clone(),
                    },
                    pas.clone(),
                ),
                rest,
            ),
            count_rest_map(source, target, pas, next, rest, xs1),
        ),
    }
}

// the number of monotone maps from source to target
fn count_maps(source: &Lattice, target: &Lattice) -> i64 {
    count_rest(source, target, &nil(), &source.elems)
}

fn atoms(i: i64, k: i64) -> Rc<List<Rc<Elem>>> {
    if i == k {
        nil()
    } else {
        cons(Rc::new(Elem::Atom(i)), atoms(i + 1, k))
    }
}

// the k-element chain 0 < 1 < ... < k - 1 (the original uses k = 2: low < high)
fn chain(k: i64) -> Lattice {
    Lattice {
        elems: atoms(0, k),
        cmp: Rc::new(|lhs, rhs| match (&**lhs, &**rhs) {
            (Elem::Atom(a), Elem::Atom(b)) => {
                if a == b {
                    Order::Equal
                } else if a < b {
                    Order::Less
                } else {
                    Order::More
                }
            }
            _ => Order::Uncomparable,
        }),
    }
}

fn run(k: i64) -> i64 {
    let l2 = chain(k);
    let l3 = maps(&l2, &l2);
    let l4 = maps(&l3, &l3);
    count_maps(&l2, &l2)
        + count_maps(&l3, &l3)
        + count_maps(&l2, &l3)
        + count_maps(&l3, &l2)
        + count_maps(&l4, &l4)
}

fn main_loop(iters: u64, k: i64) {
    let res = run(k);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, k)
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
    let k = args
        .next()
        .expect("Missing Argument k")
        .parse::<i64>()
        .expect("k must be a number");
    main_loop(iters, k)
}
