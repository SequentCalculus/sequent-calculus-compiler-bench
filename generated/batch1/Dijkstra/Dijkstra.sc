// Single-source shortest paths from node 0 with a leftist heap of (dist, node)
// and lazy deletion. The adjacency lists and the distance table are persistent
// binary search trees keyed by node id, both built perfectly balanced over [0, n).
// Graph: node u has m out-edges; the nodes in order 0, 1, ... consume two LCG states
// (seed 42) per edge: x1 gives the target (x1 / 16) % n, x2 the weight ((x2 / 65536) % 100) + 1.
// The result is the sum of the distances of the reachable nodes modulo 1000000007.
data Edges { ENil, ECons(target: i64, weight: i64, rest: Edges) }
data AdjTree { ALeaf, ANode(left: AdjTree, key: i64, edges: Edges, right: AdjTree) }
data AdjBuilt { AdjBuilt(tree: AdjTree, x: i64) }
data DistTree { DLeaf, DNode(left: DistTree, key: i64, dist: i64, right: DistTree) }
data Heap { HLeaf, HNode(rank: i64, dist: i64, node: i64, left: Heap, right: Heap) }

def inf(): i64 {
  1000000000
}

def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

def skip(k: i64, x: i64): i64 {
  if k == 0 {
    x
  } else {
    skip(k - 1, lcg(x))
  }
}

def gen_edges(e: i64, m: i64, n: i64, x: i64): Edges {
  if e < m {
    let x1: i64 = lcg(x);
    let x2: i64 = lcg(x1);
    ECons((x1 / 16) % n, ((x2 / 65536) % 100) + 1, gen_edges(e + 1, m, n, x2))
  } else {
    ENil
  }
}

// builds the nodes [lo, hi) in order, starting from LCG state x
def build_adj(lo: i64, hi: i64, m: i64, n: i64, x: i64): AdjBuilt {
  if lo < hi {
    let mid: i64 = (lo + hi) / 2;
    build_adj(lo, mid, m, n, x).case {
      AdjBuilt(left, x1) =>
        let es: Edges = gen_edges(0, m, n, x1);
        build_adj(mid + 1, hi, m, n, skip(2 * m, x1)).case {
          AdjBuilt(right, x2) => AdjBuilt(ANode(left, mid, es, right), x2)
        }
    }
  } else {
    AdjBuilt(ALeaf, x)
  }
}

def lookup_adj(t: AdjTree, k: i64): Edges {
  t.case {
    ALeaf => ENil,
    ANode(left, key, es, right) =>
      if k < key {
        lookup_adj(left, k)
      } else {
        if key < k {
          lookup_adj(right, k)
        } else {
          es
        }
      }
  }
}

def build_dist(lo: i64, hi: i64): DistTree {
  if lo < hi {
    let mid: i64 = (lo + hi) / 2;
    DNode(build_dist(lo, mid), mid, inf(), build_dist(mid + 1, hi))
  } else {
    DLeaf
  }
}

def lookup_dist(t: DistTree, k: i64): i64 {
  t.case {
    DLeaf => inf(),
    DNode(left, key, d, right) =>
      if k < key {
        lookup_dist(left, k)
      } else {
        if key < k {
          lookup_dist(right, k)
        } else {
          d
        }
      }
  }
}

def update_dist(t: DistTree, k: i64, v: i64): DistTree {
  t.case {
    DLeaf => DNode(DLeaf, k, v, DLeaf),
    DNode(left, key, d, right) =>
      if k < key {
        DNode(update_dist(left, k, v), key, d, right)
      } else {
        if key < k {
          DNode(left, key, d, update_dist(right, k, v))
        } else {
          DNode(left, key, v, right)
        }
      }
  }
}

def sum_dist(t: DistTree, acc: i64): i64 {
  t.case {
    DLeaf => acc,
    DNode(left, key, d, right) =>
      if d < inf() {
        sum_dist(right, (sum_dist(left, acc) + d) % 1000000007)
      } else {
        sum_dist(right, sum_dist(left, acc))
      }
  }
}

def rank(h: Heap): i64 {
  h.case {
    HLeaf => 0,
    HNode(r, d, u, left, right) => r
  }
}

def make_node(d: i64, u: i64, a: Heap, b: Heap): Heap {
  if rank(b) <= rank(a) {
    HNode(rank(b) + 1, d, u, a, b)
  } else {
    HNode(rank(a) + 1, d, u, b, a)
  }
}

def merge(h1: Heap, h2: Heap): Heap {
  h1.case {
    HLeaf => h2,
    HNode(r1, d1, u1, l1, rest1) => h2.case {
      HLeaf => h1,
      HNode(r2, d2, u2, l2, rest2) =>
        if d1 <= d2 {
          make_node(d1, u1, l1, merge(rest1, h2))
        } else {
          make_node(d2, u2, l2, merge(h1, rest2))
        }
    }
  }
}

def insert(h: Heap, d: i64, u: i64): Heap {
  merge(HNode(1, d, u, HLeaf, HLeaf), h)
}

def dijkstra(h: Heap, dist: DistTree, adj: AdjTree): DistTree {
  h.case {
    HLeaf => dist,
    HNode(r, d, u, left, right) =>
      let rest: Heap = merge(left, right);
      if lookup_dist(dist, u) < d {
        dijkstra(rest, dist, adj)
      } else {
        relax(lookup_adj(adj, u), d, rest, dist, adj)
      }
  }
}

def relax(es: Edges, d: i64, h: Heap, dist: DistTree, adj: AdjTree): DistTree {
  es.case {
    ENil => dijkstra(h, dist, adj),
    ECons(v, w, rest) =>
      let nd: i64 = d + w;
      if nd < lookup_dist(dist, v) {
        relax(rest, d, insert(h, nd, v), update_dist(dist, v, nd), adj)
      } else {
        relax(rest, d, h, dist, adj)
      }
  }
}

def run(n: i64, m: i64): i64 {
  build_adj(0, n, m, n, 42).case {
    AdjBuilt(adj, x) =>
      let dist: DistTree = update_dist(build_dist(0, n), 0, 0);
      sum_dist(dijkstra(insert(HLeaf, 0, 0), dist, adj), 0)
  }
}

def main_loop(iters: i64, n: i64, m: i64): i64 {
  let res: i64 = run(n, m);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, n, m)
  }
}

def main(iters: i64, n: i64, m: i64): i64 {
  main_loop(iters, n, m)
}
