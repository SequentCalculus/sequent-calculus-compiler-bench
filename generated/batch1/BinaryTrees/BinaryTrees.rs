enum Tree {
    Leaf,
    Node(Box<Tree>, Box<Tree>),
}

fn make(d: i64) -> Tree {
    if d == 0 {
        Tree::Node(Box::new(Tree::Leaf), Box::new(Tree::Leaf))
    } else {
        Tree::Node(Box::new(make(d - 1)), Box::new(make(d - 1)))
    }
}

fn check(t: Tree) -> i64 {
    match t {
        Tree::Leaf => 0,
        Tree::Node(l, r) => 1 + check(*l) + check(*r),
    }
}

fn pow2(n: i64) -> i64 {
    if n == 0 { 1 } else { 2 * pow2(n - 1) }
}

fn loop_iters(i: i64, d: i64, acc: i64) -> i64 {
    if i == 0 {
        acc
    } else {
        loop_iters(i - 1, d, acc + check(make(d)))
    }
}

fn loop_depths(d: i64, min_depth: i64, max_depth: i64, acc: i64) -> i64 {
    if max_depth < d {
        acc
    } else {
        let iters = pow2(max_depth - d + min_depth);
        loop_depths(d + 2, min_depth, max_depth, acc + loop_iters(iters, d, 0))
    }
}

fn run(n: i64) -> i64 {
    let min_depth = 4;
    let max_depth = std::cmp::max(min_depth + 2, n);
    let stretch = check(make(max_depth + 1));
    let long_lived = make(max_depth);
    let res = loop_depths(min_depth, min_depth, max_depth, 0);
    stretch + res + check(long_lived)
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
