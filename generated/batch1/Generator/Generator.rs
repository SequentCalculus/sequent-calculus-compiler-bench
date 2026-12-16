use std::rc::Rc;

enum Tree {
    Leaf,
    Node(Rc<Tree>, i64, Rc<Tree>),
}

enum Step {
    Done,
    Yield(i64, Gen),
}

type Gen = Box<dyn FnOnce() -> Step>;

fn make(n: i64) -> Rc<Tree> {
    if n == 0 {
        Rc::new(Tree::Leaf)
    } else {
        let t = make(n - 1);
        Rc::new(Tree::Node(t.clone(), n, t))
    }
}

// CPS traversal: `k` resumes the generator after the subtree `t` is exhausted.
fn iterate(t: &Rc<Tree>, k: Gen) -> Step {
    match &**t {
        Tree::Leaf => k(),
        Tree::Node(l, v, r) => {
            let v = *v;
            let r = r.clone();
            iterate(
                l,
                Box::new(move || Step::Yield(v, Box::new(move || iterate(&r, k)))),
            )
        }
    }
}

fn generate(t: &Rc<Tree>) -> Step {
    iterate(t, Box::new(|| Step::Done))
}

fn sum(a: i64, s: Step) -> i64 {
    let mut a = a;
    let mut s = s;
    loop {
        match s {
            Step::Done => return a,
            Step::Yield(v, g) => {
                a += v;
                s = g();
            }
        }
    }
}

fn run(n: i64) -> i64 {
    sum(0, generate(&make(n)))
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
