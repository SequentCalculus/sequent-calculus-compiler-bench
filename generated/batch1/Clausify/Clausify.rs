use std::rc::Rc;

enum Formula {
    Sym(i64),
    Not(Rc<Formula>),
    Dis(Rc<Formula>, Rc<Formula>),
    Con(Rc<Formula>, Rc<Formula>),
    Imp(Rc<Formula>, Rc<Formula>),
    Eqv(Rc<Formula>, Rc<Formula>),
}

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

struct Clause {
    pos: Rc<List<i64>>,
    neg: Rc<List<i64>>,
}

fn sym(s: i64) -> Rc<Formula> {
    Rc::new(Formula::Sym(s))
}

fn not(p: Rc<Formula>) -> Rc<Formula> {
    Rc::new(Formula::Not(p))
}

fn dis(p: Rc<Formula>, q: Rc<Formula>) -> Rc<Formula> {
    Rc::new(Formula::Dis(p, q))
}

fn con(p: Rc<Formula>, q: Rc<Formula>) -> Rc<Formula> {
    Rc::new(Formula::Con(p, q))
}

fn imp(p: Rc<Formula>, q: Rc<Formula>) -> Rc<Formula> {
    Rc::new(Formula::Imp(p, q))
}

fn eqv(p: Rc<Formula>, q: Rc<Formula>) -> Rc<Formula> {
    Rc::new(Formula::Eqv(p, q))
}

fn nil<A>() -> Rc<List<A>> {
    Rc::new(List::Nil)
}

fn cons<A>(x: A, xs: Rc<List<A>>) -> Rc<List<A>> {
    Rc::new(List::Cons(x, xs))
}

// eliminate connectives other than not, disjunction and conjunction
fn elim(f: &Rc<Formula>) -> Rc<Formula> {
    match &**f {
        Formula::Sym(s) => sym(*s),
        Formula::Not(p) => not(elim(p)),
        Formula::Dis(p, q) => dis(elim(p), elim(q)),
        Formula::Con(p, q) => con(elim(p), elim(q)),
        Formula::Imp(p, q) => dis(not(elim(p)), elim(q)),
        Formula::Eqv(p, q) => con(
            elim(&imp(p.clone(), q.clone())),
            elim(&imp(q.clone(), p.clone())),
        ),
    }
}

// shift negation to innermost positions
fn negin(f: &Rc<Formula>) -> Rc<Formula> {
    match &**f {
        Formula::Not(p) => match &**p {
            Formula::Not(p1) => negin(p1),
            Formula::Dis(p1, q1) => con(negin(&not(p1.clone())), negin(&not(q1.clone()))),
            Formula::Con(p1, q1) => dis(negin(&not(p1.clone())), negin(&not(q1.clone()))),
            _ => f.clone(),
        },
        Formula::Dis(p, q) => dis(negin(p), negin(q)),
        Formula::Con(p, q) => con(negin(p), negin(q)),
        _ => f.clone(),
    }
}

fn conjunct(f: &Rc<Formula>) -> bool {
    matches!(&**f, Formula::Con(_, _))
}

// shift disjunction within conjunction
fn disin(f: &Rc<Formula>) -> Rc<Formula> {
    match &**f {
        Formula::Dis(p, q) => match (&**p, &**q) {
            (_, Formula::Con(q1, r)) => con(
                disin(&dis(p.clone(), q1.clone())),
                disin(&dis(p.clone(), r.clone())),
            ),
            (Formula::Con(p1, q1), _) => con(
                disin(&dis(p1.clone(), q.clone())),
                disin(&dis(q1.clone(), q.clone())),
            ),
            _ => {
                let dp = disin(p);
                let dq = disin(q);
                if conjunct(&dp) || conjunct(&dq) {
                    disin(&dis(dp, dq))
                } else {
                    dis(dp, dq)
                }
            }
        },
        Formula::Con(p, q) => con(disin(p), disin(q)),
        _ => f.clone(),
    }
}

// split conjunctive proposition into a list of conjuncts
fn split(f: &Rc<Formula>, a: Rc<List<Rc<Formula>>>) -> Rc<List<Rc<Formula>>> {
    match &**f {
        Formula::Con(p, q) => split(p, split(q, a)),
        _ => cons(f.clone(), a),
    }
}

// insertion of an item into an ordered list
fn insert(x: i64, l: &Rc<List<i64>>) -> Rc<List<i64>> {
    match &**l {
        List::Nil => cons(x, nil()),
        List::Cons(y, ys) => {
            if x < *y {
                cons(x, l.clone())
            } else if *y < x {
                cons(*y, insert(x, ys))
            } else {
                l.clone()
            }
        }
    }
}

// separate positive and negative literals, eliminating duplicates
fn clause_loop(f: &Rc<Formula>, x: Clause) -> Clause {
    match &**f {
        Formula::Dis(p, q) => clause_loop(p, clause_loop(q, x)),
        Formula::Sym(s) => Clause {
            pos: insert(*s, &x.pos),
            neg: x.neg,
        },
        Formula::Not(p) => match &**p {
            Formula::Sym(s) => Clause {
                pos: x.pos,
                neg: insert(*s, &x.neg),
            },
            _ => x,
        },
        _ => x,
    }
}

fn clause(f: &Rc<Formula>) -> Clause {
    clause_loop(
        f,
        Clause {
            pos: nil(),
            neg: nil(),
        },
    )
}

fn elem(x: i64, l: &Rc<List<i64>>) -> bool {
    match &**l {
        List::Nil => false,
        List::Cons(y, ys) => {
            if x == *y {
                true
            } else {
                elem(x, ys)
            }
        }
    }
}

fn any_elem(c: &Rc<List<i64>>, a: &Rc<List<i64>>) -> bool {
    match &**c {
        List::Nil => false,
        List::Cons(x, xs) => {
            if elem(*x, a) {
                true
            } else {
                any_elem(xs, a)
            }
        }
    }
}

// remove clauses that are tautologies
fn tautclause(cl: &Clause) -> bool {
    any_elem(&cl.pos, &cl.neg)
}

// lexicographic comparison of literal lists: -1, 0 or 1
fn compare_list(l1: &Rc<List<i64>>, l2: &Rc<List<i64>>) -> i64 {
    match (&**l1, &**l2) {
        (List::Nil, List::Nil) => 0,
        (List::Nil, List::Cons(_, _)) => -1,
        (List::Cons(_, _), List::Nil) => 1,
        (List::Cons(x, xs), List::Cons(y, ys)) => {
            if x < y {
                -1
            } else if y < x {
                1
            } else {
                compare_list(xs, ys)
            }
        }
    }
}

fn compare_clause(cl1: &Clause, cl2: &Clause) -> i64 {
    let r = compare_list(&cl1.pos, &cl2.pos);
    if r == 0 {
        compare_list(&cl1.neg, &cl2.neg)
    } else {
        r
    }
}

fn insert_clause(x: Clause, l: Rc<List<Clause>>) -> Rc<List<Clause>> {
    match &*l {
        List::Nil => cons(x, nil()),
        List::Cons(y, ys) => {
            let r = compare_clause(&x, y);
            if r < 0 {
                cons(x, l)
            } else if r > 0 {
                let y = Clause {
                    pos: y.pos.clone(),
                    neg: y.neg.clone(),
                };
                cons(y, insert_clause(x, ys.clone()))
            } else {
                l
            }
        }
    }
}

// form unique clausal axioms excluding tautologies
fn unicl(a: &Rc<List<Rc<Formula>>>) -> Rc<List<Clause>> {
    match &**a {
        List::Nil => nil(),
        List::Cons(p, ps) => {
            let x = unicl(ps);
            let cp = clause(p);
            if tautclause(&cp) {
                x
            } else {
                insert_clause(cp, x)
            }
        }
    }
}

fn clauses(f: &Rc<Formula>) -> Rc<List<Clause>> {
    unicl(&split(&disin(&negin(&elim(f))), nil()))
}

fn sum_list(l: &Rc<List<i64>>) -> i64 {
    match &**l {
        List::Nil => 0,
        List::Cons(x, xs) => x + sum_list(xs),
    }
}

// number of clauses plus the sum of all their literals
fn check(cs: &Rc<List<Clause>>) -> i64 {
    match &**cs {
        List::Nil => 0,
        List::Cons(cl, rest) => 1 + sum_list(&cl.pos) + sum_list(&cl.neg) + check(rest),
    }
}

// (a = a = a) as parsed by NoFib's clausify: a = (a = a)
fn eqv3(v: i64) -> Rc<Formula> {
    eqv(sym(v), eqv(sym(v), sym(v)))
}

// (a = a = a) = (a = a = a) = (a = a = a)
fn formula(v: i64) -> Rc<Formula> {
    eqv(eqv3(v), eqv(eqv3(v), eqv3(v)))
}

fn run_loop(i: i64, acc: i64) -> i64 {
    if i == 0 {
        acc
    } else {
        run_loop(i - 1, acc + check(&clauses(&formula(i))))
    }
}

fn main_loop(iters: u64, n: i64) {
    let res = run_loop(n, 0);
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
