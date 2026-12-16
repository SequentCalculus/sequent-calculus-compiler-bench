data List[A] { Nil, Cons(a: A, as: List[A]) }
data Tree { Leaf, Node(left: Tree, key: i64, right: Tree) }

def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

def make_list(n: i64, x: i64): List[i64] {
  if n == 0 {
    Nil
  } else {
    let y: i64 = lcg(x);
    Cons(y, make_list(n - 1, y))
  }
}

def insert(x: i64, t: Tree): Tree {
  t.case {
    Leaf => Node(Leaf, x, Leaf),
    Node(l, y, r) =>
      if x < y {
        Node(insert(x, l), y, r)
      } else {
        Node(l, y, insert(x, r))
      }
  }
}

def build(l: List[i64], t: Tree): Tree {
  l.case[i64] {
    Nil => t,
    Cons(x, xs) => build(xs, insert(x, t))
  }
}

def flatten(t: Tree, acc: List[i64]): List[i64] {
  t.case {
    Leaf => acc,
    Node(l, y, r) => flatten(l, Cons(y, flatten(r, acc)))
  }
}

def tree_sort(l: List[i64]): List[i64] {
  flatten(build(l, Leaf), Nil)
}

def checksum(l: List[i64], acc: i64): i64 {
  l.case[i64] {
    Nil => acc,
    Cons(x, xs) => checksum(xs, ((acc * 31) + x) % 1000000007)
  }
}

def run(n: i64): i64 {
  let l: List[i64] = make_list(n, 42);
  checksum(tree_sort(l), 0)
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
