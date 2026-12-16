enum Tree {
    Leaf,
    Node(Box<Tree>, i64, Box<Tree>),
}

enum Ctx {
    Top,
    L(Box<Ctx>, i64, Box<Tree>),
    R(Box<Tree>, i64, Box<Ctx>),
}

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

fn make(d: i64) -> Tree {
    if d == 0 {
        Tree::Leaf
    } else {
        Tree::Node(Box::new(make(d - 1)), 0, Box::new(make(d - 1)))
    }
}

fn sum_tree(t: &Tree) -> i64 {
    match t {
        Tree::Leaf => 0,
        Tree::Node(l, v, r) => sum_tree(l) + v + sum_tree(r),
    }
}

fn incr(t: Tree) -> Tree {
    match t {
        Tree::Leaf => Tree::Leaf,
        Tree::Node(l, v, r) => Tree::Node(l, v + 1, r),
    }
}

fn zip_up(t: Tree, c: Ctx) -> Tree {
    match c {
        Ctx::Top => t,
        Ctx::L(c1, v, r) => zip_up(Tree::Node(Box::new(t), v, r), *c1),
        Ctx::R(l, v, c1) => zip_up(Tree::Node(l, v, Box::new(t)), *c1),
    }
}

fn walk(mut m: i64, mut x: i64, mut t: Tree, mut c: Ctx, mut ups: i64) -> i64 {
    loop {
        if m == 0 {
            return sum_tree(&zip_up(t, c)) + ups;
        }
        let y = lcg(x);
        let dir = y % 3;
        let go_up = dir == 0 || matches!(t, Tree::Leaf);
        if go_up {
            match c {
                Ctx::Top => {
                    t = incr(t);
                    c = Ctx::Top;
                }
                Ctx::L(c1, v, r) => {
                    t = incr(Tree::Node(Box::new(t), v, r));
                    c = *c1;
                    ups += 1;
                }
                Ctx::R(l, v, c1) => {
                    t = incr(Tree::Node(l, v, Box::new(t)));
                    c = *c1;
                    ups += 1;
                }
            }
        } else {
            match t {
                Tree::Leaf => unreachable!(),
                Tree::Node(l, v, r) => {
                    if dir == 1 {
                        t = incr(*l);
                        c = Ctx::L(Box::new(c), v, r);
                    } else {
                        t = incr(*r);
                        c = Ctx::R(l, v, Box::new(c));
                    }
                }
            }
        }
        m -= 1;
        x = y;
    }
}

fn run(d: i64, m: i64) -> i64 {
    walk(m, 42, make(d), Ctx::Top, 0)
}

fn main_loop(iters: u64, d: i64, m: i64) {
    let res = run(d, m);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, d, m)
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
    let d = args
        .next()
        .expect("Missing Argument d")
        .parse::<i64>()
        .expect("d must be a number");
    let m = args
        .next()
        .expect("Missing Argument m")
        .parse::<i64>()
        .expect("m must be a number");
    main_loop(iters, d, m)
}
