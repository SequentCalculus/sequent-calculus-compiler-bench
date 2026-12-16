data Tree { Leaf, Node(left: Tree, v: i64, right: Tree) }

def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

// Complete binary tree of depth d; the node with seed s holds the value
// (s / 65536) % 10000 and its children get the seeds lcg(s) and lcg(s + 1).
def make(d: i64, s: i64): Tree {
  if d == 0 {
    Leaf
  } else {
    Node(make(d - 1, lcg(s)), (s / 65536) % 10000, make(d - 1, lcg(s + 1)))
  }
}

// Depth-first search that jumps to k with value + depth at the first node
// holding the target; returns 0 if the target is not in the tree.
def find(t: Tree, target: i64, depth: i64, k: cns i64): i64 {
  t.case {
    Leaf => 0,
    Node(l, v, r) =>
      if v == target {
        goto k (v + depth)
      } else {
        find(l, target, depth + 1, k) + find(r, target, depth + 1, k)
      }
  }
}

def search(t: Tree, target: i64): i64 {
  label k { find(t, target, 0, k) }
}

def loop(q: i64, t: Tree, s: i64, acc: i64): i64 {
  if q == 0 {
    acc
  } else {
    let s1: i64 = lcg(s);
    loop(q - 1, t, s1, acc + search(t, s1 % 1000))
  }
}

def run(d: i64, m: i64): i64 {
  let t: Tree = make(d, lcg(42));
  loop(m, t, 42, 0)
}

def main_loop(iters: i64, d: i64, m: i64): i64 {
  let res: i64 = run(d, m);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, d, m)
  }
}

def main(iters: i64, d: i64, m: i64): i64 {
  main_loop(iters, d, m)
}
