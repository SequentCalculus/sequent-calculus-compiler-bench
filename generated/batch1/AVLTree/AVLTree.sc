data Tree { Leaf, Node(left: Tree, key: i64, right: Tree, height: i64) }

def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

def max(a: i64, b: i64): i64 {
  if a >= b {
    a
  } else {
    b
  }
}

def height(t: Tree): i64 {
  t.case {
    Leaf => 0,
    Node(l, k, r, h) => h
  }
}

def node(l: Tree, k: i64, r: Tree): Tree {
  Node(l, k, r, 1 + max(height(l), height(r)))
}

// rebalance a node whose subtrees differ in height by at most 2
def balance(l: Tree, k: i64, r: Tree): Tree {
  if height(l) > (height(r) + 1) {
    l.case {
      Leaf => node(l, k, r),
      Node(ll, lk, lr, lh) =>
        if height(ll) >= height(lr) {
          node(ll, lk, node(lr, k, r))
        } else {
          lr.case {
            Leaf => node(l, k, r),
            Node(lrl, lrk, lrr, lrh) => node(node(ll, lk, lrl), lrk, node(lrr, k, r))
          }
        }
    }
  } else {
    if height(r) > (height(l) + 1) {
      r.case {
        Leaf => node(l, k, r),
        Node(rl, rk, rr, rh) =>
          if height(rr) >= height(rl) {
            node(node(l, k, rl), rk, rr)
          } else {
            rl.case {
              Leaf => node(l, k, r),
              Node(rll, rlk, rlr, rlh) => node(node(l, k, rll), rlk, node(rlr, rk, rr))
            }
          }
      }
    } else {
      node(l, k, r)
    }
  }
}

def insert(x: i64, t: Tree): Tree {
  t.case {
    Leaf => Node(Leaf, x, Leaf, 1),
    Node(l, k, r, h) =>
      if x < k {
        balance(insert(x, l), k, r)
      } else {
        if x > k {
          balance(l, k, insert(x, r))
        } else {
          Node(l, k, r, h)
        }
      }
  }
}

def min_key(t: Tree): i64 {
  t.case {
    Leaf => -1,
    Node(l, k, r, h) => l.case {
      Leaf => k,
      Node(ll, lk, lr, lh) => min_key(l)
    }
  }
}

def delete_min(t: Tree): Tree {
  t.case {
    Leaf => Leaf,
    Node(l, k, r, h) => l.case {
      Leaf => r,
      Node(ll, lk, lr, lh) => balance(delete_min(l), k, r)
    }
  }
}

def delete(x: i64, t: Tree): Tree {
  t.case {
    Leaf => Leaf,
    Node(l, k, r, h) =>
      if x < k {
        balance(delete(x, l), k, r)
      } else {
        if x > k {
          balance(l, k, delete(x, r))
        } else {
          r.case {
            Leaf => l,
            Node(rl, rk, rr, rh) => balance(l, min_key(r), delete_min(r))
          }
        }
      }
  }
}

def size(t: Tree): i64 {
  t.case {
    Leaf => 0,
    Node(l, k, r, h) => (size(l) + 1) + size(r)
  }
}

// insert the keys of the first n LCG values starting after seed x
def insert_all(n: i64, x: i64, t: Tree): Tree {
  if n == 0 {
    t
  } else {
    let y: i64 = lcg(x);
    insert_all(n - 1, y, insert(y % 1000000, t))
  }
}

// delete the keys of the first n LCG values starting after seed x
def delete_all(n: i64, x: i64, t: Tree): Tree {
  if n == 0 {
    t
  } else {
    let y: i64 = lcg(x);
    delete_all(n - 1, y, delete(y % 1000000, t))
  }
}

def run(n: i64): i64 {
  let t: Tree = delete_all(n / 2, 42, insert_all(n, 42, Leaf));
  (size(t) * 100) + height(t)
}

def main_loop(iters: i64, n: i64): i64 {
  let res: i64 = run(n);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, n)
  }
}

def main(iters: i64, n: i64): i64 {
  main_loop(iters, n)
}
