data Tree { Leaf, Node(l: Tree, v: i64, r: Tree) }
data Ctx { Top, L(c: Ctx, v: i64, r: Tree), R(l: Tree, v: i64, c: Ctx) }

def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

def make(d: i64): Tree {
  if d == 0 {
    Leaf
  } else {
    Node(make(d - 1), 0, make(d - 1))
  }
}

def sum_tree(t: Tree): i64 {
  t.case {
    Leaf => 0,
    Node(l, v, r) => sum_tree(l) + (v + sum_tree(r))
  }
}

def incr(t: Tree): Tree {
  t.case {
    Leaf => Leaf,
    Node(l, v, r) => Node(l, v + 1, r)
  }
}

def zip_up(t: Tree, c: Ctx): Tree {
  c.case {
    Top => t,
    L(c1, v, r) => zip_up(Node(t, v, r), c1),
    R(l, v, c1) => zip_up(Node(l, v, t), c1)
  }
}

def go_up(m: i64, x: i64, t: Tree, c: Ctx, ups: i64): i64 {
  c.case {
    Top => walk(m - 1, x, incr(t), Top, ups),
    L(c1, v, r) => walk(m - 1, x, incr(Node(t, v, r)), c1, ups + 1),
    R(l, v, c1) => walk(m - 1, x, incr(Node(l, v, t)), c1, ups + 1)
  }
}

def walk(m: i64, x: i64, t: Tree, c: Ctx, ups: i64): i64 {
  if m == 0 {
    sum_tree(zip_up(t, c)) + ups
  } else {
    let y: i64 = lcg(x);
    let dir: i64 = y % 3;
    if dir == 0 {
      go_up(m, y, t, c, ups)
    } else {
      t.case {
        Leaf => go_up(m, y, t, c, ups),
        Node(l, v, r) =>
          if dir == 1 {
            walk(m - 1, y, incr(l), L(c, v, r), ups)
          } else {
            walk(m - 1, y, incr(r), R(l, v, c), ups)
          }
      }
    }
  }
}

def run(d: i64, m: i64): i64 {
  walk(m, 42, make(d), Top, 0)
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
