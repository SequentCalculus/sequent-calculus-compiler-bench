enum Tree {
    Leaf,
    Node(Box<Tree>, i64, Box<Tree>, i64),
}

use Tree::*;

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

fn max(a: i64, b: i64) -> i64 {
    if a >= b { a } else { b }
}

fn height(t: &Tree) -> i64 {
    match t {
        Leaf => 0,
        Node(_, _, _, h) => *h,
    }
}

fn node(l: Tree, k: i64, r: Tree) -> Tree {
    let h = 1 + max(height(&l), height(&r));
    Node(Box::new(l), k, Box::new(r), h)
}

// rebalance a node whose subtrees differ in height by at most 2
fn balance(l: Tree, k: i64, r: Tree) -> Tree {
    if height(&l) > height(&r) + 1 {
        match l {
            Leaf => node(l, k, r),
            Node(ll, lk, lr, lh) => {
                if height(&ll) >= height(&lr) {
                    node(*ll, lk, node(*lr, k, r))
                } else {
                    match *lr {
                        Leaf => node(Node(ll, lk, lr, lh), k, r),
                        Node(lrl, lrk, lrr, _) => node(node(*ll, lk, *lrl), lrk, node(*lrr, k, r)),
                    }
                }
            }
        }
    } else if height(&r) > height(&l) + 1 {
        match r {
            Leaf => node(l, k, r),
            Node(rl, rk, rr, rh) => {
                if height(&rr) >= height(&rl) {
                    node(node(l, k, *rl), rk, *rr)
                } else {
                    match *rl {
                        Leaf => node(l, k, Node(rl, rk, rr, rh)),
                        Node(rll, rlk, rlr, _) => node(node(l, k, *rll), rlk, node(*rlr, rk, *rr)),
                    }
                }
            }
        }
    } else {
        node(l, k, r)
    }
}

fn insert(x: i64, t: Tree) -> Tree {
    match t {
        Leaf => Node(Box::new(Leaf), x, Box::new(Leaf), 1),
        Node(l, k, r, h) => {
            if x < k {
                balance(insert(x, *l), k, *r)
            } else if x > k {
                balance(*l, k, insert(x, *r))
            } else {
                Node(l, k, r, h)
            }
        }
    }
}

fn min_key(t: &Tree) -> i64 {
    match t {
        Leaf => -1,
        Node(l, k, _, _) => match **l {
            Leaf => *k,
            Node(_, _, _, _) => min_key(l),
        },
    }
}

fn delete_min(t: Tree) -> Tree {
    match t {
        Leaf => Leaf,
        Node(l, k, r, _) => match *l {
            Leaf => *r,
            l => balance(delete_min(l), k, *r),
        },
    }
}

fn delete(x: i64, t: Tree) -> Tree {
    match t {
        Leaf => Leaf,
        Node(l, k, r, _) => {
            if x < k {
                balance(delete(x, *l), k, *r)
            } else if x > k {
                balance(*l, k, delete(x, *r))
            } else {
                match *r {
                    Leaf => *l,
                    r => {
                        let m = min_key(&r);
                        balance(*l, m, delete_min(r))
                    }
                }
            }
        }
    }
}

fn size(t: &Tree) -> i64 {
    match t {
        Leaf => 0,
        Node(l, _, r, _) => (size(l) + 1) + size(r),
    }
}

// insert the keys of the first n LCG values starting after seed x
fn insert_all(n: i64, x: i64, t: Tree) -> Tree {
    if n == 0 {
        t
    } else {
        let y = lcg(x);
        insert_all(n - 1, y, insert(y % 1000000, t))
    }
}

// delete the keys of the first n LCG values starting after seed x
fn delete_all(n: i64, x: i64, t: Tree) -> Tree {
    if n == 0 {
        t
    } else {
        let y = lcg(x);
        delete_all(n - 1, y, delete(y % 1000000, t))
    }
}

fn run(n: i64) -> i64 {
    let t = delete_all(n / 2, 42, insert_all(n, 42, Leaf));
    (size(&t) * 100) + height(&t)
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
