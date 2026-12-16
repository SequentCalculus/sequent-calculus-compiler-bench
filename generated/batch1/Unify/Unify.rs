// First-order Robinson unification with occurs check, see Unify.sc
use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

enum Term {
    V(i64),
    F(i64, Rc<List<Rc<Term>>>),
}

type Subst = Rc<List<(i64, Rc<Term>)>>;

const NUM_VARS: i64 = 6;

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

fn gen_term(d: i64, off: i64, s: i64) -> (Rc<Term>, i64) {
    let s1 = lcg(s);
    let h = s1 / 65536;
    if d == 0 || h % 4 == 0 {
        gen_leaf(off, h, s1)
    } else {
        let (ts, s2) = gen_args(1 + ((h / 4) % 3), d - 1, off, s1);
        (Rc::new(Term::F((h / 12) % 4, ts)), s2)
    }
}

fn gen_leaf(off: i64, h: i64, s: i64) -> (Rc<Term>, i64) {
    if (h / 4) % 2 == 0 {
        (Rc::new(Term::V(off + ((h / 8) % NUM_VARS))), s)
    } else {
        (Rc::new(Term::F(4 + ((h / 8) % 3), Rc::new(List::Nil))), s)
    }
}

fn gen_args(n: i64, d: i64, off: i64, s: i64) -> (Rc<List<Rc<Term>>>, i64) {
    if n == 0 {
        (Rc::new(List::Nil), s)
    } else {
        let (t, s1) = gen_term(d, off, s);
        let (ts, s2) = gen_args(n - 1, d, off, s1);
        (Rc::new(List::Cons(t, ts)), s2)
    }
}

fn gen_subst(v: i64, s: i64) -> (Subst, i64) {
    if v == NUM_VARS {
        (Rc::new(List::Nil), s)
    } else {
        let s1 = lcg(s);
        let h = s1 / 65536;
        if h % 3 == 0 {
            gen_subst(v + 1, s1)
        } else {
            let (t, s2) = gen_term(2, NUM_VARS, s1);
            let (rest, s3) = gen_subst(v + 1, s2);
            (Rc::new(List::Cons((v, t), rest)), s3)
        }
    }
}

fn apply_subst(s: &Subst, t: &Rc<Term>) -> Rc<Term> {
    match &**t {
        Term::V(x) => lookup_apply(s, *x, t),
        Term::F(f, args) => Rc::new(Term::F(*f, apply_list(s, args))),
    }
}

fn lookup_apply(s: &List<(i64, Rc<Term>)>, x: i64, t: &Rc<Term>) -> Rc<Term> {
    match s {
        List::Nil => t.clone(),
        List::Cons((y, u), rest) => {
            if x == *y {
                u.clone()
            } else {
                lookup_apply(rest, x, t)
            }
        }
    }
}

fn apply_list(s: &Subst, ts: &List<Rc<Term>>) -> Rc<List<Rc<Term>>> {
    match ts {
        List::Nil => Rc::new(List::Nil),
        List::Cons(t, rest) => Rc::new(List::Cons(apply_subst(s, t), apply_list(s, rest))),
    }
}

fn walk(s: &Subst, t: &Rc<Term>) -> Rc<Term> {
    match &**t {
        Term::V(x) => walk_var(s, s, *x, t),
        Term::F(_, _) => t.clone(),
    }
}

fn walk_var(s: &Subst, cur: &List<(i64, Rc<Term>)>, x: i64, t: &Rc<Term>) -> Rc<Term> {
    match cur {
        List::Nil => t.clone(),
        List::Cons((y, u), rest) => {
            if x == *y {
                walk(s, u)
            } else {
                walk_var(s, rest, x, t)
            }
        }
    }
}

fn occurs(s: &Subst, x: i64, t: &Rc<Term>) -> bool {
    match &*walk(s, t) {
        Term::V(y) => x == *y,
        Term::F(_, args) => occurs_list(s, x, args),
    }
}

fn occurs_list(s: &Subst, x: i64, ts: &List<Rc<Term>>) -> bool {
    match ts {
        List::Nil => false,
        List::Cons(t, rest) => {
            if occurs(s, x, t) {
                true
            } else {
                occurs_list(s, x, rest)
            }
        }
    }
}

fn bind_var(s: &Subst, x: i64, t: Rc<Term>) -> Option<Subst> {
    if occurs(s, x, &t) {
        None
    } else {
        Some(Rc::new(List::Cons((x, t), s.clone())))
    }
}

fn unify(s: &Subst, a: &Rc<Term>, b: &Rc<Term>) -> Option<Subst> {
    let wa = walk(s, a);
    let wb = walk(s, b);
    match &*wa {
        Term::V(x) => match &*wb {
            Term::V(y) => {
                if x == y {
                    Some(s.clone())
                } else {
                    Some(Rc::new(List::Cons((*x, wb.clone()), s.clone())))
                }
            }
            Term::F(_, _) => bind_var(s, *x, wb.clone()),
        },
        Term::F(f, ts1) => match &*wb {
            Term::V(y) => bind_var(s, *y, wa.clone()),
            Term::F(g, ts2) => {
                if f == g {
                    unify_list(s.clone(), ts1, ts2)
                } else {
                    None
                }
            }
        },
    }
}

fn unify_list(s: Subst, ts1: &List<Rc<Term>>, ts2: &List<Rc<Term>>) -> Option<Subst> {
    match ts1 {
        List::Nil => match ts2 {
            List::Nil => Some(s),
            List::Cons(_, _) => None,
        },
        List::Cons(a, arest) => match ts2 {
            List::Nil => None,
            List::Cons(b, brest) => {
                let s1 = unify(&s, a, b)?;
                unify_list(s1, arest, brest)
            }
        },
    }
}

fn resolve(s: &Subst, t: &Rc<Term>) -> Rc<Term> {
    let w = walk(s, t);
    match &*w {
        Term::V(_) => w.clone(),
        Term::F(f, args) => Rc::new(Term::F(*f, resolve_list(s, args))),
    }
}

fn resolve_list(s: &Subst, ts: &List<Rc<Term>>) -> Rc<List<Rc<Term>>> {
    match ts {
        List::Nil => Rc::new(List::Nil),
        List::Cons(t, rest) => Rc::new(List::Cons(resolve(s, t), resolve_list(s, rest))),
    }
}

fn size(t: &Term) -> i64 {
    match t {
        Term::V(_) => 1,
        Term::F(_, args) => 1 + size_list(args),
    }
}

fn size_list(ts: &List<Rc<Term>>) -> i64 {
    match ts {
        List::Nil => 0,
        List::Cons(t, rest) => size(t) + size_list(rest),
    }
}

fn make_pair(k: i64, d: i64, s: i64) -> (Rc<Term>, Rc<Term>, i64) {
    let (t1, s1) = gen_term(d, 0, s);
    if k % 4 == 3 {
        let (t2, s2) = gen_term(d, 0, s1);
        (t1, t2, s2)
    } else {
        let (sigma, s2) = gen_subst(0, s1);
        if k % 4 == 0 {
            let t2 = apply_subst(&sigma, &t1);
            (t1, t2, s2)
        } else if k % 4 == 1 {
            (apply_subst(&sigma, &t1), t1, s2)
        } else {
            let c = k % NUM_VARS;
            let cyc_term = Rc::new(Term::F(
                0,
                Rc::new(List::Cons(Rc::new(Term::V(c)), Rc::new(List::Nil))),
            ));
            let cyclic = Rc::new(List::Cons((c, cyc_term), sigma));
            let t2 = apply_subst(&cyclic, &t1);
            (t1, t2, s2)
        }
    }
}

fn run_loop(k: i64, m: i64, d: i64, s: i64, succ: i64, total: i64) -> i64 {
    if k == m {
        (succ * 1000) + (total % 1000)
    } else {
        let (a, b, s1) = make_pair(k, d, s);
        match unify(&Rc::new(List::Nil), &a, &b) {
            None => run_loop(k + 1, m, d, s1, succ, total),
            Some(mgu) => run_loop(
                k + 1,
                m,
                d,
                s1,
                succ + 1,
                (total + size(&resolve(&mgu, &a))) % 1000000007,
            ),
        }
    }
}

fn run(m: i64, d: i64) -> i64 {
    run_loop(0, m, d, 42, 0, 0)
}

fn main_loop(iters: u64, m: i64, d: i64) {
    let res = run(m, d);
    if iters == 1 {
        println!("{}", res);
    } else {
        main_loop(iters - 1, m, d)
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
    let m = args
        .next()
        .expect("Missing Argument m")
        .parse::<i64>()
        .expect("m must be a number");
    let d = args
        .next()
        .expect("Missing Argument d")
        .parse::<i64>()
        .expect("d must be a number");
    main_loop(iters, m, d)
}
