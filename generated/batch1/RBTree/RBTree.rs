#[derive(Clone, Copy, PartialEq)]
enum Color {
    Red,
    Black,
}

enum Tree {
    Leaf,
    Node(Color, Box<Tree>, i64, bool, Box<Tree>),
}

use Color::*;
use Tree::*;

fn node(c: Color, l: Tree, k: i64, v: bool, r: Tree) -> Tree {
    Node(c, Box::new(l), k, v, Box::new(r))
}

fn is_red(t: &Tree) -> bool {
    match t {
        Node(Red, _, _, _, _) => true,
        _ => false,
    }
}

fn balance_left(l: Tree, k: i64, v: bool, r: Tree) -> Tree {
    match l {
        Leaf => Leaf,
        Node(_, ly, ky, vy, ry) => match (*ly, *ry) {
            (Node(Red, lx, kx, vx, rx), ry) => node(
                Red,
                Node(Black, lx, kx, vx, rx),
                ky,
                vy,
                node(Black, ry, k, v, r),
            ),
            (ly, Node(Red, lx, kx, vx, rx)) => node(
                Red,
                node(Black, ly, ky, vy, *lx),
                kx,
                vx,
                node(Black, *rx, k, v, r),
            ),
            (lx, rx) => node(Black, node(Red, lx, ky, vy, rx), k, v, r),
        },
    }
}

fn balance_right(l: Tree, k: i64, v: bool, r: Tree) -> Tree {
    match r {
        Leaf => Leaf,
        Node(_, ly, ky, vy, ry) => match (*ly, *ry) {
            (Node(Red, lx, kx, vx, rx), ry) => node(
                Red,
                node(Black, l, k, v, *lx),
                kx,
                vx,
                node(Black, *rx, ky, vy, ry),
            ),
            (lx, Node(Red, ly, kz, vz, ry)) => node(
                Red,
                node(Black, l, k, v, lx),
                ky,
                vy,
                Node(Black, ly, kz, vz, ry),
            ),
            (lx, rx) => node(Black, l, k, v, node(Red, lx, ky, vy, rx)),
        },
    }
}

fn ins(t: Tree, k: i64, v: bool) -> Tree {
    match t {
        Leaf => node(Red, Leaf, k, v, Leaf),
        Node(Red, l, kx, vx, r) => {
            if k < kx {
                node(Red, ins(*l, k, v), kx, vx, *r)
            } else if k > kx {
                node(Red, *l, kx, vx, ins(*r, k, v))
            } else {
                Node(Red, l, k, v, r)
            }
        }
        Node(Black, l, kx, vx, r) => {
            if k < kx {
                if is_red(&l) {
                    balance_left(ins(*l, k, v), kx, vx, *r)
                } else {
                    node(Black, ins(*l, k, v), kx, vx, *r)
                }
            } else if k > kx {
                if is_red(&r) {
                    balance_right(*l, kx, vx, ins(*r, k, v))
                } else {
                    node(Black, *l, kx, vx, ins(*r, k, v))
                }
            } else {
                Node(Black, l, k, v, r)
            }
        }
    }
}

fn set_black(t: Tree) -> Tree {
    match t {
        Node(_, l, k, v, r) => Node(Black, l, k, v, r),
        Leaf => Leaf,
    }
}

fn insert(t: Tree, k: i64, v: bool) -> Tree {
    set_black(ins(t, k, v))
}

fn count(t: &Tree, acc: i64) -> i64 {
    match t {
        Leaf => acc,
        Node(_, l, _, v, r) => {
            if *v {
                count(r, count(l, acc) + 1)
            } else {
                count(r, count(l, acc))
            }
        }
    }
}

fn make_tree_aux(n: i64, t: Tree) -> Tree {
    if n <= 0 {
        t
    } else {
        let n1 = n - 1;
        make_tree_aux(n1, insert(t, n1, n1 % 10 == 0))
    }
}

fn make_tree(n: i64) -> Tree {
    make_tree_aux(n, Leaf)
}

fn run(n: i64) -> i64 {
    count(&make_tree(n), 0)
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
