use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

enum Tree {
    Leaf,
    Node(Box<Tree>, i64, Box<Tree>),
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

fn insert(x: i64, t: Tree) -> Tree {
    match t {
        Tree::Leaf => Tree::Node(Box::new(Tree::Leaf), x, Box::new(Tree::Leaf)),
        Tree::Node(l, y, r) => {
            if x < y {
                Tree::Node(Box::new(insert(x, *l)), y, r)
            } else {
                Tree::Node(l, y, Box::new(insert(x, *r)))
            }
        }
    }
}

fn build(l: &List<i64>, t: Tree) -> Tree {
    match l {
        List::Nil => t,
        List::Cons(x, xs) => build(xs, insert(*x, t)),
    }
}

fn flatten(t: Tree, acc: List<i64>) -> List<i64> {
    match t {
        Tree::Leaf => acc,
        Tree::Node(l, y, r) => flatten(*l, List::Cons(y, Rc::new(flatten(*r, acc)))),
    }
}

fn tree_sort(l: &List<i64>) -> List<i64> {
    flatten(build(l, Tree::Leaf), List::Nil)
}

fn checksum(l: &List<i64>, acc: i64) -> i64 {
    match l {
        List::Nil => acc,
        List::Cons(x, xs) => checksum(xs, ((acc * 31) + x) % 1000000007),
    }
}

fn run(n: i64) -> i64 {
    let l = make_list(n, 42);
    checksum(&tree_sort(&l), 0)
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
