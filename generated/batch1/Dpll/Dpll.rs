use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

enum Res {
    Sat(i64),
    Unsat(i64),
}

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

fn has_var(c: &List<i64>, vr: i64) -> bool {
    match c {
        List::Nil => false,
        List::Cons(l, ls) => {
            if *l == vr {
                true
            } else if *l == -vr {
                true
            } else {
                has_var(ls, vr)
            }
        }
    }
}

// A clause of k literals over distinct variables 1..v.
fn gen_clause(x: i64, v: i64, k: i64, acc: List<i64>) -> (List<i64>, i64) {
    if k == 0 {
        (acc, x)
    } else {
        let x1 = lcg(x);
        let vr = ((x1 / 65536) % v) + 1;
        if has_var(&acc, vr) {
            gen_clause(x1, v, k, acc)
        } else {
            let x2 = lcg(x1);
            if ((x2 / 65536) % 2) == 0 {
                gen_clause(x2, v, k - 1, List::Cons(vr, Rc::new(acc)))
            } else {
                gen_clause(x2, v, k - 1, List::Cons(-vr, Rc::new(acc)))
            }
        }
    }
}

// A random 3-SAT formula with nc clauses over v variables.
fn gen_formula(x: i64, v: i64, nc: i64, acc: List<List<i64>>) -> (List<List<i64>>, i64) {
    if nc == 0 {
        (acc, x)
    } else {
        let (c, x2) = gen_clause(x, v, 3, List::Nil);
        gen_formula(x2, v, nc - 1, List::Cons(c, Rc::new(acc)))
    }
}

fn contains(c: &List<i64>, l: i64) -> bool {
    match c {
        List::Nil => false,
        List::Cons(y, ys) => {
            if *y == l {
                true
            } else {
                contains(ys, l)
            }
        }
    }
}

fn remove(c: &List<i64>, l: i64) -> List<i64> {
    match c {
        List::Nil => List::Nil,
        List::Cons(y, ys) => {
            if *y == l {
                remove(ys, l)
            } else {
                List::Cons(*y, Rc::new(remove(ys, l)))
            }
        }
    }
}

// Simplify the clause set by setting literal l to true.
fn assign(cs: &List<List<i64>>, l: i64) -> List<List<i64>> {
    match cs {
        List::Nil => List::Nil,
        List::Cons(c, rest) => {
            if contains(c, l) {
                assign(rest, l)
            } else {
                List::Cons(remove(c, -l), Rc::new(assign(rest, l)))
            }
        }
    }
}

fn has_empty(cs: &List<List<i64>>) -> bool {
    match cs {
        List::Nil => false,
        List::Cons(c, rest) => match c {
            List::Nil => true,
            List::Cons(_, _) => has_empty(rest),
        },
    }
}

// The literal of the first unit clause, or 0 if there is none.
fn find_unit(cs: &List<List<i64>>) -> i64 {
    match cs {
        List::Nil => 0,
        List::Cons(c, rest) => match c {
            List::Nil => find_unit(rest),
            List::Cons(l, ls) => match **ls {
                List::Nil => *l,
                List::Cons(_, _) => find_unit(rest),
            },
        },
    }
}

// DPLL with unit propagation, splitting on the first literal of the first clause;
// d counts the decisions (splits) made so far.
fn dpll(cs: &List<List<i64>>, d: i64) -> Res {
    match cs {
        List::Nil => Res::Sat(d),
        List::Cons(c, _) => {
            if has_empty(cs) {
                Res::Unsat(d)
            } else {
                let u = find_unit(cs);
                if u == 0 {
                    match c {
                        List::Nil => Res::Unsat(d),
                        List::Cons(l, _) => match dpll(&assign(cs, *l), d + 1) {
                            Res::Sat(d1) => Res::Sat(d1),
                            Res::Unsat(d1) => dpll(&assign(cs, -*l), d1),
                        },
                    }
                } else {
                    dpll(&assign(cs, u), d)
                }
            }
        }
    }
}

// Solve m random instances; returns sat * 1000 + (decisions % 1000).
fn solve_all(i: i64, m: i64, v: i64, nc: i64, x: i64, sat: i64, d: i64) -> i64 {
    if i == m {
        (sat * 1000) + (d % 1000)
    } else {
        let (cs, x2) = gen_formula(x, v, nc, List::Nil);
        match dpll(&cs, d) {
            Res::Sat(d1) => solve_all(i + 1, m, v, nc, x2, sat + 1, d1),
            Res::Unsat(d1) => solve_all(i + 1, m, v, nc, x2, sat, d1),
        }
    }
}

fn run(m: i64, v: i64) -> i64 {
    solve_all(0, m, v, ((426 * v) + 50) / 100, 42, 0, 0)
}

fn main_loop(iters: u64, m: i64, v: i64) {
    let res = run(m, v);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, m, v)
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
    let v = args
        .next()
        .expect("Missing Argument v")
        .parse::<i64>()
        .expect("v must be a number");
    main_loop(iters, m, v)
}
