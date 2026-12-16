data List[A] { Nil, Cons(a: A, as: List[A]) }
data Tree { Node(rank: i64, elem: i64, children: List[Tree]) }
data Pair { MkPair(tree: Tree, heap: List[Tree]) }

// Binomial heap (Okasaki, Purely Functional Data Structures, Section 3.2):
// a list of binomial trees in increasing order of rank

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

def rev(l: List[Tree], acc: List[Tree]): List[Tree] {
  l.case[Tree] {
    Nil => acc,
    Cons(t, ts) => rev(ts, Cons(t, acc))
  }
}

def rank(t: Tree): i64 {
  t.case {
    Node(r, x, c) => r
  }
}

def root(t: Tree): i64 {
  t.case {
    Node(r, x, c) => x
  }
}

def link(t1: Tree, t2: Tree): Tree {
  t1.case {
    Node(r, x1, c1) => t2.case {
      Node(r2, x2, c2) =>
        if x1 <= x2 {
          Node(r + 1, x1, Cons(t2, c1))
        } else {
          Node(r + 1, x2, Cons(t1, c2))
        }
    }
  }
}

def ins_tree(t: Tree, ts: List[Tree]): List[Tree] {
  ts.case[Tree] {
    Nil => Cons(t, Nil),
    Cons(t2, ts2) =>
      if rank(t) < rank(t2) {
        Cons(t, ts)
      } else {
        ins_tree(link(t, t2), ts2)
      }
  }
}

def insert(x: i64, ts: List[Tree]): List[Tree] {
  ins_tree(Node(0, x, Nil), ts)
}

def merge(ts1: List[Tree], ts2: List[Tree]): List[Tree] {
  ts1.case[Tree] {
    Nil => ts2,
    Cons(t1, ts1r) => ts2.case[Tree] {
      Nil => ts1,
      Cons(t2, ts2r) =>
        if rank(t1) < rank(t2) {
          Cons(t1, merge(ts1r, ts2))
        } else {
          if rank(t2) < rank(t1) {
            Cons(t2, merge(ts1, ts2r))
          } else {
            ins_tree(link(t1, t2), merge(ts1r, ts2r))
          }
        }
    }
  }
}

def remove_min_tree(ts: List[Tree]): Pair {
  ts.case[Tree] {
    Nil => MkPair(Node(0, -1, Nil), Nil),
    Cons(t, rest) => rest.case[Tree] {
      Nil => MkPair(t, Nil),
      Cons(t3, ts3) => remove_min_tree(rest).case {
        MkPair(t2, ts2) =>
          if root(t) <= root(t2) {
            MkPair(t, rest)
          } else {
            MkPair(t2, Cons(t, ts2))
          }
      }
    }
  }
}

def find_min(ts: List[Tree]): i64 {
  remove_min_tree(ts).case {
    MkPair(t, rest) => root(t)
  }
}

def delete_min(ts: List[Tree]): List[Tree] {
  remove_min_tree(ts).case {
    MkPair(t, ts2) => t.case {
      Node(r, x, ts1) => merge(rev(ts1, Nil), ts2)
    }
  }
}

def build(l: List[i64], h: List[Tree]): List[Tree] {
  l.case[i64] {
    Nil => h,
    Cons(x, xs) => build(xs, insert(x, h))
  }
}

// repeatedly remove the minimum, producing the sorted list
def drain(h: List[Tree]): List[i64] {
  h.case[Tree] {
    Nil => Nil,
    Cons(t, ts) => Cons(find_min(h), drain(delete_min(h)))
  }
}

def heap_sort(l: List[i64]): List[i64] {
  drain(build(l, Nil))
}

def checksum(l: List[i64], acc: i64): i64 {
  l.case[i64] {
    Nil => acc,
    Cons(x, xs) => checksum(xs, ((acc * 31) + x) % 1000000007)
  }
}

def run(n: i64): i64 {
  let l: List[i64] = make_list(n, 42);
  checksum(heap_sort(l), 0)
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
