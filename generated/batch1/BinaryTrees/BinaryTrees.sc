data Tree { Leaf, Node(left: Tree, right: Tree) }

def make(d: i64): Tree {
  if d == 0 {
    Node(Leaf, Leaf)
  } else {
    Node(make(d - 1), make(d - 1))
  }
}

def check(t: Tree): i64 {
  t.case {
    Leaf => 0,
    Node(l, r) => 1 + (check(l) + check(r))
  }
}

def pow2(n: i64): i64 {
  if n == 0 {
    1
  } else {
    2 * pow2(n - 1)
  }
}

def max(a: i64, b: i64): i64 {
  if a < b {
    b
  } else {
    a
  }
}

def loop_iters(i: i64, d: i64, acc: i64): i64 {
  if i == 0 {
    acc
  } else {
    loop_iters(i - 1, d, acc + check(make(d)))
  }
}

def loop_depths(d: i64, min_depth: i64, max_depth: i64, acc: i64): i64 {
  if max_depth < d {
    acc
  } else {
    let iters: i64 = pow2((max_depth - d) + min_depth);
    loop_depths(d + 2, min_depth, max_depth, acc + loop_iters(iters, d, 0))
  }
}

def run(n: i64): i64 {
  let min_depth: i64 = 4;
  let max_depth: i64 = max(min_depth + 2, n);
  let stretch: i64 = check(make(max_depth + 1));
  let long_lived: Tree = make(max_depth);
  let res: i64 = loop_depths(min_depth, min_depth, max_depth, 0);
  stretch + (res + check(long_lived))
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
