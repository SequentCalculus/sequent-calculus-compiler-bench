data Tree { Leaf(x: i64), Node(x: i64, t1: Tree, t2: Tree) }
data RList { RNil, RCons(w: i64, t: Tree, rest: RList) }

def ral_cons(x: i64, ts: RList): RList {
  ts.case {
    RNil => RCons(1, Leaf(x), RNil),
    RCons(w1, t1, rest1) => rest1.case {
      RNil => RCons(1, Leaf(x), ts),
      RCons(w2, t2, rest2) =>
        if w1 == w2 {
          RCons((1 + w1) + w2, Node(x, t1, t2), rest2)
        } else {
          RCons(1, Leaf(x), ts)
        }
    }
  }
}

def tree_lookup(w: i64, i: i64, t: Tree): i64 {
  t.case {
    Leaf(x) =>
      if i == 0 {
        x
      } else {
        0
      },
    Node(x, t1, t2) =>
      if i == 0 {
        x
      } else {
        let h: i64 = w / 2;
        if i <= h {
          tree_lookup(h, i - 1, t1)
        } else {
          tree_lookup(h, (i - 1) - h, t2)
        }
      }
  }
}

def tree_update(w: i64, i: i64, y: i64, t: Tree): Tree {
  t.case {
    Leaf(x) =>
      if i == 0 {
        Leaf(y)
      } else {
        t
      },
    Node(x, t1, t2) =>
      if i == 0 {
        Node(y, t1, t2)
      } else {
        let h: i64 = w / 2;
        if i <= h {
          Node(x, tree_update(h, i - 1, y, t1), t2)
        } else {
          Node(x, t1, tree_update(h, (i - 1) - h, y, t2))
        }
      }
  }
}

def ral_lookup(i: i64, ts: RList): i64 {
  ts.case {
    RNil => 0,
    RCons(w, t, rest) =>
      if i < w {
        tree_lookup(w, i, t)
      } else {
        ral_lookup(i - w, rest)
      }
  }
}

def ral_update(i: i64, y: i64, ts: RList): RList {
  ts.case {
    RNil => RNil,
    RCons(w, t, rest) =>
      if i < w {
        RCons(w, tree_update(w, i, y, t), rest)
      } else {
        RCons(w, t, ral_update(i - w, y, rest))
      }
  }
}

def build(i: i64, n: i64, ts: RList): RList {
  if i == n {
    ts
  } else {
    build(i + 1, n, ral_cons(i, ts))
  }
}

def update_all(i: i64, n: i64, ts: RList): RList {
  if i == n {
    ts
  } else {
    let y: i64 = ((ral_lookup(i, ts) * 2) + i) % 1000000007;
    update_all(i + 1, n, ral_update(i, y, ts))
  }
}

def sum_all(i: i64, n: i64, ts: RList, acc: i64): i64 {
  if i == n {
    acc
  } else {
    sum_all(i + 1, n, ts, (acc + ral_lookup(i, ts)) % 1000000007)
  }
}

def run(n: i64): i64 {
  let ts: RList = build(0, n, RNil);
  let ts2: RList = update_all(0, n, ts);
  sum_all(0, n, ts2, 0)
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
