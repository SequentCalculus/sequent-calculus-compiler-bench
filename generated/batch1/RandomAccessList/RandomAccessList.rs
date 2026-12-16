use std::rc::Rc;

enum Tree {
    Leaf(i64),
    Node(i64, Rc<Tree>, Rc<Tree>),
}

enum RList {
    RNil,
    RCons(i64, Rc<Tree>, Rc<RList>),
}

fn ral_cons(x: i64, ts: Rc<RList>) -> Rc<RList> {
    if let RList::RCons(w1, t1, rest1) = &*ts {
        if let RList::RCons(w2, t2, rest2) = &**rest1 {
            if w1 == w2 {
                return Rc::new(RList::RCons(
                    1 + w1 + w2,
                    Rc::new(Tree::Node(x, t1.clone(), t2.clone())),
                    rest2.clone(),
                ));
            }
        }
    }
    Rc::new(RList::RCons(1, Rc::new(Tree::Leaf(x)), ts))
}

fn tree_lookup(w: i64, i: i64, t: &Tree) -> i64 {
    match t {
        Tree::Leaf(x) => {
            if i == 0 {
                *x
            } else {
                0
            }
        }
        Tree::Node(x, t1, t2) => {
            if i == 0 {
                *x
            } else {
                let h = w / 2;
                if i <= h {
                    tree_lookup(h, i - 1, t1)
                } else {
                    tree_lookup(h, i - 1 - h, t2)
                }
            }
        }
    }
}

fn tree_update(w: i64, i: i64, y: i64, t: &Rc<Tree>) -> Rc<Tree> {
    match &**t {
        Tree::Leaf(_) => {
            if i == 0 {
                Rc::new(Tree::Leaf(y))
            } else {
                t.clone()
            }
        }
        Tree::Node(x, t1, t2) => {
            if i == 0 {
                Rc::new(Tree::Node(y, t1.clone(), t2.clone()))
            } else {
                let h = w / 2;
                if i <= h {
                    Rc::new(Tree::Node(*x, tree_update(h, i - 1, y, t1), t2.clone()))
                } else {
                    Rc::new(Tree::Node(*x, t1.clone(), tree_update(h, i - 1 - h, y, t2)))
                }
            }
        }
    }
}

fn ral_lookup(i: i64, ts: &RList) -> i64 {
    match ts {
        RList::RNil => 0,
        RList::RCons(w, t, rest) => {
            if i < *w {
                tree_lookup(*w, i, t)
            } else {
                ral_lookup(i - w, rest)
            }
        }
    }
}

fn ral_update(i: i64, y: i64, ts: &Rc<RList>) -> Rc<RList> {
    match &**ts {
        RList::RNil => ts.clone(),
        RList::RCons(w, t, rest) => {
            if i < *w {
                Rc::new(RList::RCons(*w, tree_update(*w, i, y, t), rest.clone()))
            } else {
                Rc::new(RList::RCons(*w, t.clone(), ral_update(i - w, y, rest)))
            }
        }
    }
}

fn build(n: i64) -> Rc<RList> {
    let mut ts = Rc::new(RList::RNil);
    for i in 0..n {
        ts = ral_cons(i, ts);
    }
    ts
}

fn update_all(n: i64, mut ts: Rc<RList>) -> Rc<RList> {
    for i in 0..n {
        let y = ((ral_lookup(i, &ts) * 2) + i) % 1000000007;
        ts = ral_update(i, y, &ts);
    }
    ts
}

fn sum_all(n: i64, ts: &RList) -> i64 {
    let mut acc = 0;
    for i in 0..n {
        acc = (acc + ral_lookup(i, ts)) % 1000000007;
    }
    acc
}

fn run(n: i64) -> i64 {
    let ts = build(n);
    let ts2 = update_all(n, ts);
    sum_all(n, &ts2)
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
