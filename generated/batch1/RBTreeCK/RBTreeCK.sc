data Bool { True, False }
data List[A] { Nil, Cons(a: A, as: List[A]) }
data Color { Red, Black }
data Tree { Leaf, Node(color: Color, left: Tree, key: i64, value: Bool, right: Tree) }

def is_red(t: Tree): Bool {
  t.case {
    Leaf => False,
    Node(c, l, k, v, r) => c.case {
      Red => True,
      Black => False
    }
  }
}

// Node(_, ly, ky, vy, Node(Red, lx, kx, vx, rx)) and the fall-through case of balance_left
def balance_left2(ly: Tree, ky: i64, vy: Bool, ry: Tree, k: i64, v: Bool, r: Tree): Tree {
  ry.case {
    Leaf => Node(Black, Node(Red, ly, ky, vy, ry), k, v, r),
    Node(c, lx, kx, vx, rx) => c.case {
      Red => Node(Red, Node(Black, ly, ky, vy, lx), kx, vx, Node(Black, rx, k, v, r)),
      Black => Node(Black, Node(Red, ly, ky, vy, ry), k, v, r)
    }
  }
}

def balance_left(l: Tree, k: i64, v: Bool, r: Tree): Tree {
  l.case {
    Leaf => Leaf,
    Node(cy, ly, ky, vy, ry) => ly.case {
      Leaf => balance_left2(ly, ky, vy, ry, k, v, r),
      Node(c, lx, kx, vx, rx) => c.case {
        Red => Node(Red, Node(Black, lx, kx, vx, rx), ky, vy, Node(Black, ry, k, v, r)),
        Black => balance_left2(ly, ky, vy, ry, k, v, r)
      }
    }
  }
}

// Node(_, lx, kx, vx, Node(Red, ly, ky, vy, ry)) and the fall-through case of balance_right
def balance_right2(l: Tree, k: i64, v: Bool, lx: Tree, kx: i64, vx: Bool, rx: Tree): Tree {
  rx.case {
    Leaf => Node(Black, l, k, v, Node(Red, lx, kx, vx, rx)),
    Node(c, ly, ky, vy, ry) => c.case {
      Red => Node(Red, Node(Black, l, k, v, lx), kx, vx, Node(Black, ly, ky, vy, ry)),
      Black => Node(Black, l, k, v, Node(Red, lx, kx, vx, rx))
    }
  }
}

def balance_right(l: Tree, k: i64, v: Bool, r: Tree): Tree {
  r.case {
    Leaf => Leaf,
    Node(cy, ly, ky, vy, ry) => ly.case {
      Leaf => balance_right2(l, k, v, ly, ky, vy, ry),
      Node(c, lx, kx, vx, rx) => c.case {
        Red => Node(Red, Node(Black, l, k, v, lx), kx, vx, Node(Black, rx, ky, vy, ry)),
        Black => balance_right2(l, k, v, ly, ky, vy, ry)
      }
    }
  }
}

def ins(t: Tree, k: i64, v: Bool): Tree {
  t.case {
    Leaf => Node(Red, Leaf, k, v, Leaf),
    Node(c, l, kx, vx, r) => c.case {
      Red =>
        if k < kx {
          Node(Red, ins(l, k, v), kx, vx, r)
        } else {
          if k > kx {
            Node(Red, l, kx, vx, ins(r, k, v))
          } else {
            Node(Red, l, k, v, r)
          }
        },
      Black =>
        if k < kx {
          is_red(l).case {
            True => balance_left(ins(l, k, v), kx, vx, r),
            False => Node(Black, ins(l, k, v), kx, vx, r)
          }
        } else {
          if k > kx {
            is_red(r).case {
              True => balance_right(l, kx, vx, ins(r, k, v)),
              False => Node(Black, l, kx, vx, ins(r, k, v))
            }
          } else {
            Node(Black, l, k, v, r)
          }
        }
    }
  }
}

def set_black(t: Tree): Tree {
  t.case {
    Leaf => t,
    Node(c, l, k, v, r) => Node(Black, l, k, v, r)
  }
}

def insert(t: Tree, k: i64, v: Bool): Tree {
  set_black(ins(t, k, v))
}

def count(t: Tree, acc: i64): i64 {
  t.case {
    Leaf => acc,
    Node(c, l, k, v, r) => v.case {
      True => count(r, count(l, acc) + 1),
      False => count(r, count(l, acc))
    }
  }
}

def make_tree_aux(n: i64, t: Tree, acc: List[Tree]): List[Tree] {
  if n <= 0 {
    Cons(t, acc)
  } else {
    let n1: i64 = n - 1;
    let t1: Tree = if (n1 % 10) == 0 { insert(t, n1, True) } else { insert(t, n1, False) };
    if (n1 % 5) == 0 {
      make_tree_aux(n1, t1, Cons(t1, acc))
    } else {
      make_tree_aux(n1, t1, acc)
    }
  }
}

def make_tree(n: i64): List[Tree] {
  make_tree_aux(n, Leaf, Nil)
}

def length_trees(l: List[Tree], acc: i64): i64 {
  l.case[Tree] {
    Nil => acc,
    Cons(t, ts) => length_trees(ts, acc + 1)
  }
}

def count_head(l: List[Tree]): i64 {
  l.case[Tree] {
    Nil => 0,
    Cons(t, ts) => count(t, 0)
  }
}

def run(n: i64): i64 {
  make_tree(n).case[Tree] {
    Nil => 0,
    Cons(t, saved) => count(t, 0) + (length_trees(saved, 0) + count_head(saved))
  }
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
