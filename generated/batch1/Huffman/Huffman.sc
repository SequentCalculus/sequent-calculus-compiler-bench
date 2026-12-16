data List[A] { Nil, Cons(a: A, as: List[A]) }
data HTree { HLeaf(s: i64), HNode(l: HTree, r: HTree) }
data PQueue { PNil, PCons(w: i64, t: HTree, rest: PQueue) }
data Table { TNil, TCons(s: i64, code: List[i64], rest: Table) }

def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

// skewed symbol in 0..63: product of two 6-bit fields of the LCG state, scaled down
def sym_of(x: i64): i64 {
  (((x / 65536) % 64) * ((x / 4194304) % 64)) / 64
}

def make_syms(n: i64, x: i64): List[i64] {
  if n == 0 {
    Nil
  } else {
    let y: i64 = lcg(x);
    Cons(sym_of(y), make_syms(n - 1, y))
  }
}

def zeros(k: i64): List[i64] {
  if k == 0 {
    Nil
  } else {
    Cons(0, zeros(k - 1))
  }
}

def incr_at(l: List[i64], s: i64): List[i64] {
  l.case[i64] {
    Nil => Nil,
    Cons(c, cs) =>
      if s == 0 {
        Cons(c + 1, cs)
      } else {
        Cons(c, incr_at(cs, s - 1))
      }
  }
}

def count_syms(syms: List[i64], counts: List[i64]): List[i64] {
  syms.case[i64] {
    Nil => counts,
    Cons(s, ss) => count_syms(ss, incr_at(counts, s))
  }
}

def pq_insert(w: i64, t: HTree, q: PQueue): PQueue {
  q.case {
    PNil => PCons(w, t, PNil),
    PCons(w2, t2, rest) =>
      if w2 <= w {
        PCons(w2, t2, pq_insert(w, t, rest))
      } else {
        PCons(w, t, q)
      }
  }
}

def init_queue(counts: List[i64], s: i64, q: PQueue): PQueue {
  counts.case[i64] {
    Nil => q,
    Cons(c, cs) =>
      if c == 0 {
        init_queue(cs, s + 1, q)
      } else {
        init_queue(cs, s + 1, pq_insert(c, HLeaf(s), q))
      }
  }
}

def build_tree(q: PQueue): HTree {
  q.case {
    PNil => HLeaf(0),
    PCons(w1, t1, rest) => rest.case {
      PNil => t1,
      PCons(w2, t2, rest2) => build_tree(pq_insert(w1 + w2, HNode(t1, t2), rest2))
    }
  }
}

// a lone leaf (n = 0 or a single distinct symbol) gets a dummy sibling, so every code has >= 1 bit
// (otherwise decode would loop forever on a leaf root)
def ensure_node(t: HTree): HTree {
  t.case {
    HLeaf(s) => HNode(HLeaf(s), HLeaf((s + 1) % 64)),
    HNode(l, r) => HNode(l, r)
  }
}

def rev_loop(l: List[i64], acc: List[i64]): List[i64] {
  l.case[i64] {
    Nil => acc,
    Cons(x, xs) => rev_loop(xs, Cons(x, acc))
  }
}

def rev(l: List[i64]): List[i64] {
  rev_loop(l, Nil)
}

def make_table(t: HTree, path: List[i64], acc: Table): Table {
  t.case {
    HLeaf(s) => TCons(s, rev(path), acc),
    HNode(l, r) => make_table(l, Cons(0, path), make_table(r, Cons(1, path), acc))
  }
}

def lookup_code(s: i64, tbl: Table): List[i64] {
  tbl.case {
    TNil => Nil,
    TCons(s2, code, rest) =>
      if s == s2 {
        code
      } else {
        lookup_code(s, rest)
      }
  }
}

def append_list(l1: List[i64], l2: List[i64]): List[i64] {
  l1.case[i64] {
    Nil => l2,
    Cons(x, xs) => Cons(x, append_list(xs, l2))
  }
}

// encodes the reversed symbol list back to front, prepending each code
def encode(syms_rev: List[i64], tbl: Table, acc: List[i64]): List[i64] {
  syms_rev.case[i64] {
    Nil => acc,
    Cons(s, ss) => encode(ss, tbl, append_list(lookup_code(s, tbl), acc))
  }
}

def decode(bits: List[i64], node: HTree, root: HTree, acc: List[i64]): List[i64] {
  node.case {
    HLeaf(s) => decode(bits, root, root, Cons(s, acc)),
    HNode(l, r) => bits.case[i64] {
      Nil => rev(acc),
      Cons(b, bs) =>
        if b == 0 {
          decode(bs, l, root, acc)
        } else {
          decode(bs, r, root, acc)
        }
    }
  }
}

def list_len(l: List[i64], acc: i64): i64 {
  l.case[i64] {
    Nil => acc,
    Cons(x, xs) => list_len(xs, acc + 1)
  }
}

def checksum(l: List[i64], acc: i64): i64 {
  l.case[i64] {
    Nil => acc,
    Cons(x, xs) => checksum(xs, ((acc * 31) + x) % 1000000007)
  }
}

def run(n: i64): i64 {
  let syms: List[i64] = make_syms(n, 42);
  let counts: List[i64] = count_syms(syms, zeros(64));
  let tree: HTree = ensure_node(build_tree(init_queue(counts, 0, PNil)));
  let tbl: Table = make_table(tree, Nil, TNil);
  let bits: List[i64] = encode(rev(syms), tbl, Nil);
  let decoded: List[i64] = decode(bits, tree, tree, Nil);
  (list_len(bits, 0) + checksum(decoded, 0)) % 1000000007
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
