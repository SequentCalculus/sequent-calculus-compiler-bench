use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

enum HTree {
    HLeaf(i64),
    HNode(Rc<HTree>, Rc<HTree>),
}

enum PQueue {
    PNil,
    PCons(i64, Rc<HTree>, Rc<PQueue>),
}

enum Table {
    TNil,
    TCons(i64, Rc<List<i64>>, Rc<Table>),
}

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

// skewed symbol in 0..63: product of two 6-bit fields of the LCG state, scaled down
fn sym_of(x: i64) -> i64 {
    (((x / 65536) % 64) * ((x / 4194304) % 64)) / 64
}

fn make_syms(n: i64, x: i64) -> List<i64> {
    if n == 0 {
        List::Nil
    } else {
        let y = lcg(x);
        List::Cons(sym_of(y), Rc::new(make_syms(n - 1, y)))
    }
}

fn zeros(k: i64) -> List<i64> {
    if k == 0 {
        List::Nil
    } else {
        List::Cons(0, Rc::new(zeros(k - 1)))
    }
}

fn incr_at(l: &List<i64>, s: i64) -> List<i64> {
    match l {
        List::Nil => List::Nil,
        List::Cons(c, cs) => {
            if s == 0 {
                List::Cons(c + 1, cs.clone())
            } else {
                List::Cons(*c, Rc::new(incr_at(cs, s - 1)))
            }
        }
    }
}

fn count_syms(syms: &List<i64>, mut counts: List<i64>) -> List<i64> {
    let mut l = syms;
    while let List::Cons(s, ss) = l {
        counts = incr_at(&counts, *s);
        l = ss;
    }
    counts
}

fn pq_insert(w: i64, t: Rc<HTree>, q: &Rc<PQueue>) -> Rc<PQueue> {
    match &**q {
        PQueue::PNil => Rc::new(PQueue::PCons(w, t, Rc::new(PQueue::PNil))),
        PQueue::PCons(w2, t2, rest) => {
            if *w2 <= w {
                Rc::new(PQueue::PCons(*w2, t2.clone(), pq_insert(w, t, rest)))
            } else {
                Rc::new(PQueue::PCons(w, t, q.clone()))
            }
        }
    }
}

fn init_queue(counts: &List<i64>) -> Rc<PQueue> {
    let mut q = Rc::new(PQueue::PNil);
    let mut l = counts;
    let mut s = 0;
    while let List::Cons(c, cs) = l {
        if *c != 0 {
            q = pq_insert(*c, Rc::new(HTree::HLeaf(s)), &q);
        }
        s += 1;
        l = cs;
    }
    q
}

fn build_tree(q: &Rc<PQueue>) -> Rc<HTree> {
    match &**q {
        PQueue::PNil => Rc::new(HTree::HLeaf(0)),
        PQueue::PCons(w1, t1, rest) => match &**rest {
            PQueue::PNil => t1.clone(),
            PQueue::PCons(w2, t2, rest2) => build_tree(&pq_insert(
                w1 + w2,
                Rc::new(HTree::HNode(t1.clone(), t2.clone())),
                rest2,
            )),
        },
    }
}

// a lone leaf (n = 0 or a single distinct symbol) gets a dummy sibling, so every code has >= 1 bit
fn ensure_node(t: Rc<HTree>) -> Rc<HTree> {
    match &*t {
        HTree::HLeaf(s) => Rc::new(HTree::HNode(
            Rc::new(HTree::HLeaf(*s)),
            Rc::new(HTree::HLeaf((s + 1) % 64)),
        )),
        HTree::HNode(_, _) => t,
    }
}

fn rev(l: &List<i64>) -> List<i64> {
    let mut acc = List::Nil;
    let mut l = l;
    while let List::Cons(x, xs) = l {
        acc = List::Cons(*x, Rc::new(acc));
        l = xs;
    }
    acc
}

fn make_table(t: &HTree, path: &Rc<List<i64>>, acc: Table) -> Table {
    match t {
        HTree::HLeaf(s) => Table::TCons(*s, Rc::new(rev(path)), Rc::new(acc)),
        HTree::HNode(l, r) => {
            let acc_r = make_table(r, &Rc::new(List::Cons(1, path.clone())), acc);
            make_table(l, &Rc::new(List::Cons(0, path.clone())), acc_r)
        }
    }
}

fn lookup_code(s: i64, tbl: &Table) -> Rc<List<i64>> {
    let mut tbl = tbl;
    loop {
        match tbl {
            Table::TNil => return Rc::new(List::Nil),
            Table::TCons(s2, code, rest) => {
                if s == *s2 {
                    return code.clone();
                }
                tbl = rest;
            }
        }
    }
}

fn append_list(l1: &List<i64>, l2: Rc<List<i64>>) -> Rc<List<i64>> {
    match l1 {
        List::Nil => l2,
        List::Cons(x, xs) => Rc::new(List::Cons(*x, append_list(xs, l2))),
    }
}

// encodes the reversed symbol list back to front, prepending each code
fn encode(syms_rev: &List<i64>, tbl: &Table) -> Rc<List<i64>> {
    let mut acc = Rc::new(List::Nil);
    let mut l = syms_rev;
    while let List::Cons(s, ss) = l {
        acc = append_list(&lookup_code(*s, tbl), acc);
        l = ss;
    }
    acc
}

fn decode(bits: &List<i64>, root: &HTree) -> List<i64> {
    let mut bits = bits;
    let mut node = root;
    let mut acc = List::Nil;
    loop {
        match node {
            HTree::HLeaf(s) => {
                acc = List::Cons(*s, Rc::new(acc));
                node = root;
            }
            HTree::HNode(l, r) => match bits {
                List::Nil => return rev(&acc),
                List::Cons(b, bs) => {
                    node = if *b == 0 { l } else { r };
                    bits = bs;
                }
            },
        }
    }
}

fn list_len(l: &List<i64>) -> i64 {
    let mut acc = 0;
    let mut l = l;
    while let List::Cons(_, xs) = l {
        acc += 1;
        l = xs;
    }
    acc
}

fn checksum(l: &List<i64>) -> i64 {
    let mut acc = 0;
    let mut l = l;
    while let List::Cons(x, xs) = l {
        acc = ((acc * 31) + x) % 1000000007;
        l = xs;
    }
    acc
}

fn run(n: i64) -> i64 {
    let syms = make_syms(n, 42);
    let counts = count_syms(&syms, zeros(64));
    let tree = ensure_node(build_tree(&init_queue(&counts)));
    let tbl = make_table(&tree, &Rc::new(List::Nil), Table::TNil);
    let bits = encode(&rev(&syms), &tbl);
    let decoded = decode(&bits, &tree);
    (list_len(&bits) + checksum(&decoded)) % 1000000007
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
