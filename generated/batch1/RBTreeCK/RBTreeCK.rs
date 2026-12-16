use std::rc::Rc;

#[derive(Clone, Copy, PartialEq)]
enum Color {
    Red,
    Black,
}

// Rc instead of Box: old versions of the tree stay alive and share structure.
#[derive(Clone)]
enum Tree {
    Leaf,
    Node(Color, Rc<Tree>, i64, bool, Rc<Tree>),
}

enum List {
    Nil,
    Cons(Tree, Rc<List>),
}

use Color::*;
use Tree::*;

fn is_red(t: &Tree) -> bool {
    match t {
        Node(Red, _, _, _, _) => true,
        _ => false,
    }
}

// Only the nodes on the insertion path are rebuilt; untouched subtrees are
// shared by passing their Rc on (as the GC'd languages share the pointer).
fn balance_left(l: Tree, k: i64, v: bool, r: Rc<Tree>) -> Tree {
    match l {
        Leaf => Leaf,
        Node(_, ly, ky, vy, ry) => match (&*ly, &*ry) {
            (Node(Red, lx, kx, vx, rx), _) => Node(
                Red,
                Rc::new(Node(Black, lx.clone(), *kx, *vx, rx.clone())),
                ky,
                vy,
                Rc::new(Node(Black, ry.clone(), k, v, r)),
            ),
            (_, Node(Red, lx, kx, vx, rx)) => Node(
                Red,
                Rc::new(Node(Black, ly.clone(), ky, vy, lx.clone())),
                *kx,
                *vx,
                Rc::new(Node(Black, rx.clone(), k, v, r)),
            ),
            _ => Node(Black, Rc::new(Node(Red, ly, ky, vy, ry)), k, v, r),
        },
    }
}

fn balance_right(l: Rc<Tree>, k: i64, v: bool, r: Tree) -> Tree {
    match r {
        Leaf => Leaf,
        Node(_, ly, ky, vy, ry) => match (&*ly, &*ry) {
            (Node(Red, lx, kx, vx, rx), _) => Node(
                Red,
                Rc::new(Node(Black, l, k, v, lx.clone())),
                *kx,
                *vx,
                Rc::new(Node(Black, rx.clone(), ky, vy, ry.clone())),
            ),
            (_, Node(Red, lz, kz, vz, rz)) => Node(
                Red,
                Rc::new(Node(Black, l, k, v, ly.clone())),
                ky,
                vy,
                Rc::new(Node(Black, lz.clone(), *kz, *vz, rz.clone())),
            ),
            _ => Node(Black, l, k, v, Rc::new(Node(Red, ly, ky, vy, ry))),
        },
    }
}

fn ins(t: Tree, k: i64, v: bool) -> Tree {
    match t {
        Leaf => Node(Red, Rc::new(Leaf), k, v, Rc::new(Leaf)),
        Node(Red, l, kx, vx, r) => {
            if k < kx {
                Node(Red, Rc::new(ins(Rc::unwrap_or_clone(l), k, v)), kx, vx, r)
            } else if k > kx {
                Node(Red, l, kx, vx, Rc::new(ins(Rc::unwrap_or_clone(r), k, v)))
            } else {
                Node(Red, l, k, v, r)
            }
        }
        Node(Black, l, kx, vx, r) => {
            if k < kx {
                if is_red(&l) {
                    balance_left(ins(Rc::unwrap_or_clone(l), k, v), kx, vx, r)
                } else {
                    Node(Black, Rc::new(ins(Rc::unwrap_or_clone(l), k, v)), kx, vx, r)
                }
            } else if k > kx {
                if is_red(&r) {
                    balance_right(l, kx, vx, ins(Rc::unwrap_or_clone(r), k, v))
                } else {
                    Node(Black, l, kx, vx, Rc::new(ins(Rc::unwrap_or_clone(r), k, v)))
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

fn make_tree_aux(n: i64, t: Tree, acc: List) -> List {
    if n <= 0 {
        List::Cons(t, Rc::new(acc))
    } else {
        let n1 = n - 1;
        let t1 = insert(t, n1, n1 % 10 == 0);
        if n1 % 5 == 0 {
            make_tree_aux(n1, t1.clone(), List::Cons(t1, Rc::new(acc)))
        } else {
            make_tree_aux(n1, t1, acc)
        }
    }
}

fn make_tree(n: i64) -> List {
    make_tree_aux(n, Leaf, List::Nil)
}

fn length_trees(l: &List, acc: i64) -> i64 {
    match l {
        List::Nil => acc,
        List::Cons(_, ts) => length_trees(ts, acc + 1),
    }
}

fn count_head(l: &List) -> i64 {
    match l {
        List::Nil => 0,
        List::Cons(t, _) => count(t, 0),
    }
}

fn run(n: i64) -> i64 {
    match make_tree(n) {
        List::Nil => 0,
        List::Cons(t, saved) => count(&t, 0) + (length_trees(&saved, 0) + count_head(&saved)),
    }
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
