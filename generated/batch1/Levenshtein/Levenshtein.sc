data List[A] { Nil, Cons(a: A, as: List[A]) }

// Edit distance of two sequences of length n over the alphabet 0..3 by the
// classic row-by-row DP; each row is an immutable list built from the previous one.
// Pair p in [0, k) uses the LCG seeds 42 + p and 4242 + p (the symbol drawn from
// state x is (x / 65536) % 4); the result is the sum of the k distances.
def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

def make_seq(n: i64, x: i64): List[i64] {
  if n == 0 {
    Nil
  } else {
    let y: i64 = lcg(x);
    Cons((y / 65536) % 4, make_seq(n - 1, y))
  }
}

def init_row(j: i64, n: i64): List[i64] {
  if n < j {
    Nil
  } else {
    Cons(j, init_row(j + 1, n))
  }
}

def min(a: i64, b: i64): i64 {
  if a < b {
    a
  } else {
    b
  }
}

def cost(a: i64, b: i64): i64 {
  if a == b {
    0
  } else {
    1
  }
}

// diag = prev[j - 1], ups = prev[j..], left = cur[j - 1]
def row_loop(a: i64, bs: List[i64], diag: i64, ups: List[i64], left: i64): List[i64] {
  bs.case[i64] {
    Nil => Nil,
    Cons(b, bs2) => ups.case[i64] {
      Nil => Nil,
      Cons(up, ups2) =>
        let c: i64 = min(min(up + 1, left + 1), diag + cost(a, b));
        Cons(c, row_loop(a, bs2, up, ups2, c))
    }
  }
}

def next_row(a: i64, bs: List[i64], prev: List[i64], i: i64): List[i64] {
  prev.case[i64] {
    Nil => Nil,
    Cons(p0, ps) => Cons(i, row_loop(a, bs, p0, ps, i))
  }
}

def last(l: List[i64]): i64 {
  l.case[i64] {
    Nil => -1,
    Cons(x, xs) => xs.case[i64] {
      Nil => x,
      Cons(y, ys) => last(xs)
    }
  }
}

def rows(as: List[i64], bs: List[i64], prev: List[i64], i: i64): i64 {
  as.case[i64] {
    Nil => last(prev),
    Cons(a, as2) => rows(as2, bs, next_row(a, bs, prev, i), i + 1)
  }
}

def distance(as: List[i64], bs: List[i64], n: i64): i64 {
  rows(as, bs, init_row(0, n), 1)
}

def pairs_loop(p: i64, k: i64, n: i64, acc: i64): i64 {
  if p < k {
    let as: List[i64] = make_seq(n, 42 + p);
    let bs: List[i64] = make_seq(n, 4242 + p);
    pairs_loop(p + 1, k, n, acc + distance(as, bs, n))
  } else {
    acc
  }
}

def run(n: i64, k: i64): i64 {
  pairs_loop(0, k, n, 0)
}

def main_loop(iters: i64, n: i64, k: i64): i64 {
  let res: i64 = run(n, k);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, n, k)
  }
}

def main(iters: i64, n: i64, k: i64): i64 {
  main_loop(iters, n, k)
}
