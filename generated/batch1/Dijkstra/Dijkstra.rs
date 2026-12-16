use std::rc::Rc;

// Single-source shortest paths from node 0 with a leftist heap of (dist, node)
// and lazy deletion. The adjacency lists and the distance table are persistent
// binary search trees keyed by node id, both built perfectly balanced over [0, n).
// Graph: node u has m out-edges; the nodes in order 0, 1, ... consume two LCG states
// (seed 42) per edge: x1 gives the target (x1 / 16) % n, x2 the weight ((x2 / 65536) % 100) + 1.
// The result is the sum of the distances of the reachable nodes modulo 1000000007.
enum Edges {
    ENil,
    ECons(i64, i64, Box<Edges>),
}

enum AdjTree {
    ALeaf,
    ANode(Box<AdjTree>, i64, Edges, Box<AdjTree>),
}

enum DistTree {
    DLeaf,
    DNode(Rc<DistTree>, i64, i64, Rc<DistTree>),
}

enum Heap {
    HLeaf,
    HNode(i64, i64, i64, Box<Heap>, Box<Heap>),
}

use AdjTree::*;
use DistTree::*;
use Edges::*;
use Heap::*;

const INF: i64 = 1000000000;

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

fn skip(k: i64, x: i64) -> i64 {
    if k == 0 { x } else { skip(k - 1, lcg(x)) }
}

fn gen_edges(e: i64, m: i64, n: i64, x: i64) -> Edges {
    if e < m {
        let x1 = lcg(x);
        let x2 = lcg(x1);
        ECons(
            (x1 / 16) % n,
            ((x2 / 65536) % 100) + 1,
            Box::new(gen_edges(e + 1, m, n, x2)),
        )
    } else {
        ENil
    }
}

// builds the nodes [lo, hi) in order, starting from LCG state x
fn build_adj(lo: i64, hi: i64, m: i64, n: i64, x: i64) -> (AdjTree, i64) {
    if lo < hi {
        let mid = (lo + hi) / 2;
        let (left, x1) = build_adj(lo, mid, m, n, x);
        let es = gen_edges(0, m, n, x1);
        let (right, x2) = build_adj(mid + 1, hi, m, n, skip(2 * m, x1));
        (ANode(Box::new(left), mid, es, Box::new(right)), x2)
    } else {
        (ALeaf, x)
    }
}

fn lookup_adj(t: &AdjTree, k: i64) -> &Edges {
    match t {
        ALeaf => &ENil,
        ANode(left, key, es, right) => {
            if k < *key {
                lookup_adj(left, k)
            } else if *key < k {
                lookup_adj(right, k)
            } else {
                es
            }
        }
    }
}

fn build_dist(lo: i64, hi: i64) -> Rc<DistTree> {
    if lo < hi {
        let mid = (lo + hi) / 2;
        Rc::new(DNode(
            build_dist(lo, mid),
            mid,
            INF,
            build_dist(mid + 1, hi),
        ))
    } else {
        Rc::new(DLeaf)
    }
}

fn lookup_dist(t: &DistTree, k: i64) -> i64 {
    match t {
        DLeaf => INF,
        DNode(left, key, d, right) => {
            if k < *key {
                lookup_dist(left, k)
            } else if *key < k {
                lookup_dist(right, k)
            } else {
                *d
            }
        }
    }
}

fn update_dist(t: &Rc<DistTree>, k: i64, v: i64) -> Rc<DistTree> {
    match &**t {
        DLeaf => Rc::new(DNode(Rc::new(DLeaf), k, v, Rc::new(DLeaf))),
        DNode(left, key, d, right) => {
            if k < *key {
                Rc::new(DNode(update_dist(left, k, v), *key, *d, right.clone()))
            } else if *key < k {
                Rc::new(DNode(left.clone(), *key, *d, update_dist(right, k, v)))
            } else {
                Rc::new(DNode(left.clone(), *key, v, right.clone()))
            }
        }
    }
}

fn sum_dist(t: &DistTree, acc: i64) -> i64 {
    match t {
        DLeaf => acc,
        DNode(left, _, d, right) => {
            if *d < INF {
                sum_dist(right, (sum_dist(left, acc) + d) % 1000000007)
            } else {
                sum_dist(right, sum_dist(left, acc))
            }
        }
    }
}

fn rank(h: &Heap) -> i64 {
    match h {
        HLeaf => 0,
        HNode(r, _, _, _, _) => *r,
    }
}

fn make_node(d: i64, u: i64, a: Heap, b: Heap) -> Heap {
    if rank(&b) <= rank(&a) {
        HNode(rank(&b) + 1, d, u, Box::new(a), Box::new(b))
    } else {
        HNode(rank(&a) + 1, d, u, Box::new(b), Box::new(a))
    }
}

fn merge(h1: Heap, h2: Heap) -> Heap {
    match (h1, h2) {
        (HLeaf, h2) => h2,
        (h1, HLeaf) => h1,
        (HNode(r1, d1, u1, l1, rest1), HNode(r2, d2, u2, l2, rest2)) => {
            if d1 <= d2 {
                make_node(d1, u1, *l1, merge(*rest1, HNode(r2, d2, u2, l2, rest2)))
            } else {
                make_node(d2, u2, *l2, merge(HNode(r1, d1, u1, l1, rest1), *rest2))
            }
        }
    }
}

fn insert(h: Heap, d: i64, u: i64) -> Heap {
    merge(HNode(1, d, u, Box::new(HLeaf), Box::new(HLeaf)), h)
}

fn dijkstra(h: Heap, dist: Rc<DistTree>, adj: &AdjTree) -> Rc<DistTree> {
    match h {
        HLeaf => dist,
        HNode(_, d, u, left, right) => {
            // move the boxes into the block so their shells are freed before recursing
            let rest = {
                let (left, right) = (left, right);
                merge(*left, *right)
            };
            if lookup_dist(&dist, u) < d {
                dijkstra(rest, dist, adj)
            } else {
                relax(lookup_adj(adj, u), d, rest, dist, adj)
            }
        }
    }
}

fn relax(es: &Edges, d: i64, h: Heap, dist: Rc<DistTree>, adj: &AdjTree) -> Rc<DistTree> {
    match es {
        ENil => dijkstra(h, dist, adj),
        ECons(v, w, rest) => {
            let nd = d + w;
            if nd < lookup_dist(&dist, *v) {
                let dist2 = update_dist(&dist, *v, nd);
                // the old version is dead now, as in the other languages
                drop(dist);
                relax(rest, d, insert(h, nd, *v), dist2, adj)
            } else {
                relax(rest, d, h, dist, adj)
            }
        }
    }
}

fn run(n: i64, m: i64) -> i64 {
    let (adj, _) = build_adj(0, n, m, n, 42);
    let dist = update_dist(&build_dist(0, n), 0, 0);
    sum_dist(&dijkstra(insert(HLeaf, 0, 0), dist, &adj), 0)
}

fn main_loop(iters: u64, n: i64, m: i64) {
    let res = run(n, m);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, n, m)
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
    let m = args
        .next()
        .expect("Missing Argument m")
        .parse::<i64>()
        .expect("m must be a number");
    main_loop(iters, n, m)
}
