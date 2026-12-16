data List[A] { Nil, Cons(a: A, as: List[A]) }
data Step { Done, More(perm: List[i64], counts: List[i64]) }

def range(i: i64, n: i64): List[i64] {
  if n < i {
    Nil
  } else {
    Cons(i, range(i + 1, n))
  }
}

def append_list(l1: List[i64], l2: List[i64]): List[i64] {
  l1.case[i64] {
    Nil => l2,
    Cons(x, xs) => Cons(x, append_list(xs, l2))
  }
}

// Reverse the first h elements of l (acc collects them reversed).
def rev_prefix(l: List[i64], h: i64, acc: List[i64]): List[i64] {
  if h == 0 {
    append_list(acc, l)
  } else {
    l.case[i64] {
      Nil => acc,
      Cons(x, xs) => rev_prefix(xs, h - 1, Cons(x, acc))
    }
  }
}

def count_flips(perm: List[i64], acc: i64): i64 {
  perm.case[i64] {
    Nil => acc,
    Cons(h, t) =>
      if h == 1 {
        acc
      } else {
        count_flips(rev_prefix(perm, h, Nil), acc + 1)
      }
  }
}

def insert_at(l: List[i64], j: i64, x: i64): List[i64] {
  if j == 0 {
    Cons(x, l)
  } else {
    l.case[i64] {
      Nil => Cons(x, Nil),
      Cons(y, ys) => Cons(y, insert_at(ys, j - 1, x))
    }
  }
}

// Rotate the first m elements of perm to the left by one.
def rotate(perm: List[i64], m: i64): List[i64] {
  perm.case[i64] {
    Nil => Nil,
    Cons(x, xs) => insert_at(xs, m - 1, x)
  }
}

// Counters for the indices i..r-1 are reset to (index + 1), in front of rest.
def reset_counts(i: i64, r: i64, rest: List[i64]): List[i64] {
  if i == r {
    rest
  } else {
    Cons(i + 1, reset_counts(i + 1, r, rest))
  }
}

// Next permutation, as in the reference program; counts holds the counters for indices r..n-1.
def next_perm(perm: List[i64], r: i64, counts: List[i64]): Step {
  counts.case[i64] {
    Nil => Done,
    Cons(c, cs) =>
      let p: List[i64] = rotate(perm, r + 1);
      if 1 < c {
        More(p, reset_counts(1, r, Cons(c - 1, cs)))
      } else {
        next_perm(p, r + 1, cs)
      }
  }
}

def max_int(a: i64, b: i64): i64 {
  if a < b {
    b
  } else {
    a
  }
}

def fannkuch(perm: List[i64], counts: List[i64], sign: i64, checksum: i64, maxflips: i64): i64 {
  let flips: i64 = count_flips(perm, 0);
  let cs: i64 = checksum + (sign * flips);
  let mf: i64 = max_int(maxflips, flips);
  next_perm(perm, 1, counts).case {
    Done => (cs * 100) + mf,
    More(p, c) => fannkuch(p, c, 0 - sign, cs, mf)
  }
}

def run(n: i64): i64 {
  fannkuch(range(1, n), range(2, n), 1, 0, 0)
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
