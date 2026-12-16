data Tree { Leaf, Node(left: Tree, value: i64, right: Tree) }
data Step { Done, Yield(v: i64, next: Gen) }
codata Gen { resume(): Step }

def make(n: i64): Tree {
  if n == 0 {
    Leaf
  } else {
    let t: Tree = make(n - 1);
    Node(t, n, t)
  }
}

// CPS traversal: `k` resumes the generator after the subtree `t` is exhausted.
def iterate(t: Tree, k: Gen): Step {
  t.case {
    Leaf => k.resume(),
    Node(l, v, r) =>
      iterate(l, new { resume() => Yield(v, new { resume() => iterate(r, k) }) })
  }
}

def generate(t: Tree): Step {
  iterate(t, new { resume() => Done })
}

def sum(a: i64, s: Step): i64 {
  s.case {
    Done => a,
    Yield(v, g) => sum(a + v, g.resume())
  }
}

def run(n: i64): i64 {
  sum(0, generate(make(n)))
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
