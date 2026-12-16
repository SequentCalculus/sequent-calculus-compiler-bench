use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

fn edges(i: i64, n: i64) -> Rc<List<i64>> {
    if i == n {
        Rc::new(List::Nil)
    } else {
        let rest = edges(i + 1, n);
        let e = (i * n) + (((i * i) + 1) % n);
        if (i % 2) == 0 {
            Rc::new(List::Cons(
                e,
                Rc::new(List::Cons((i * n) + ((i + 1) % n), rest)),
            ))
        } else {
            Rc::new(List::Cons(e, rest))
        }
    }
}

fn length_list(l: &Rc<List<i64>>) -> i64 {
    match l.as_ref() {
        List::Nil => 0,
        List::Cons(_, xs) => 1 + length_list(xs),
    }
}

fn take_list(l: &Rc<List<i64>>, k: i64) -> Rc<List<i64>> {
    if k == 0 {
        Rc::new(List::Nil)
    } else {
        match l.as_ref() {
            List::Nil => Rc::new(List::Nil),
            List::Cons(x, xs) => Rc::new(List::Cons(*x, take_list(xs, k - 1))),
        }
    }
}

fn drop_list(l: &Rc<List<i64>>, k: i64) -> Rc<List<i64>> {
    if k == 0 {
        l.clone()
    } else {
        match l.as_ref() {
            List::Nil => Rc::new(List::Nil),
            List::Cons(_, xs) => drop_list(xs, k - 1),
        }
    }
}

fn union_list(xs: &Rc<List<i64>>, ys: &Rc<List<i64>>) -> Rc<List<i64>> {
    match xs.as_ref() {
        List::Nil => ys.clone(),
        List::Cons(x, xs2) => match ys.as_ref() {
            List::Nil => xs.clone(),
            List::Cons(y, ys2) => {
                if x < y {
                    Rc::new(List::Cons(*x, union_list(xs2, ys)))
                } else if y < x {
                    Rc::new(List::Cons(*y, union_list(xs, ys2)))
                } else {
                    Rc::new(List::Cons(*x, union_list(xs2, ys2)))
                }
            }
        },
    }
}

fn msort(l: &Rc<List<i64>>, len: i64) -> Rc<List<i64>> {
    if len <= 1 {
        l.clone()
    } else {
        let half = len / 2;
        union_list(
            &msort(&take_list(l, half), half),
            &msort(&drop_list(l, half), len - half),
        )
    }
}

fn succs(a: i64, b: i64, es: &Rc<List<i64>>, n: i64, acc: Rc<List<i64>>) -> Rc<List<i64>> {
    match es.as_ref() {
        List::Nil => acc,
        List::Cons(e, es2) => {
            if (e / n) < b {
                succs(a, b, es2, n, acc)
            } else if (e / n) == b {
                Rc::new(List::Cons((a * n) + (e % n), succs(a, b, es2, n, acc)))
            } else {
                acc
            }
        }
    }
}

fn compose(rs: &Rc<List<i64>>, es: &Rc<List<i64>>, n: i64) -> Rc<List<i64>> {
    match rs.as_ref() {
        List::Nil => Rc::new(List::Nil),
        List::Cons(r, rs2) => succs(r / n, r % n, es, n, compose(rs2, es, n)),
    }
}

fn closure(r: &Rc<List<i64>>, es: &Rc<List<i64>>, n: i64, len: i64) -> i64 {
    let c = compose(r, es, n);
    let r2 = union_list(r, &msort(&c, length_list(&c)));
    let len2 = length_list(&r2);
    if len2 == len {
        len
    } else {
        closure(&r2, es, n, len2)
    }
}

fn run(n: i64) -> i64 {
    let e = edges(0, n);
    let es = msort(&e, length_list(&e));
    closure(&es, &es, n, length_list(&es))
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
