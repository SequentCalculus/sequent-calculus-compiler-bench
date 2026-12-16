data List[A] { Nil, Cons(a: A, as: List[A]) }

def edges(i: i64, n: i64): List[i64] {
  if i == n {
    Nil
  } else {
    let rest: List[i64] = edges(i + 1, n);
    let e: i64 = (i * n) + (((i * i) + 1) % n);
    if (i % 2) == 0 {
      Cons(e, Cons((i * n) + ((i + 1) % n), rest))
    } else {
      Cons(e, rest)
    }
  }
}

def length_list(l: List[i64]): i64 {
  l.case[i64] {
    Nil => 0,
    Cons(x, xs) => 1 + length_list(xs)
  }
}

def take_list(l: List[i64], k: i64): List[i64] {
  if k == 0 {
    Nil
  } else {
    l.case[i64] {
      Nil => Nil,
      Cons(x, xs) => Cons(x, take_list(xs, k - 1))
    }
  }
}

def drop_list(l: List[i64], k: i64): List[i64] {
  if k == 0 {
    l
  } else {
    l.case[i64] {
      Nil => Nil,
      Cons(x, xs) => drop_list(xs, k - 1)
    }
  }
}

def union_list(xs: List[i64], ys: List[i64]): List[i64] {
  xs.case[i64] {
    Nil => ys,
    Cons(x, xs2) =>
      ys.case[i64] {
        Nil => xs,
        Cons(y, ys2) =>
          if x < y {
            Cons(x, union_list(xs2, ys))
          } else {
            if y < x {
              Cons(y, union_list(xs, ys2))
            } else {
              Cons(x, union_list(xs2, ys2))
            }
          }
      }
  }
}

def msort(l: List[i64], len: i64): List[i64] {
  if len <= 1 {
    l
  } else {
    let half: i64 = len / 2;
    union_list(msort(take_list(l, half), half), msort(drop_list(l, half), len - half))
  }
}

def succs(a: i64, b: i64, es: List[i64], n: i64, acc: List[i64]): List[i64] {
  es.case[i64] {
    Nil => acc,
    Cons(e, es2) =>
      if (e / n) < b {
        succs(a, b, es2, n, acc)
      } else {
        if (e / n) == b {
          Cons((a * n) + (e % n), succs(a, b, es2, n, acc))
        } else {
          acc
        }
      }
  }
}

def compose(rs: List[i64], es: List[i64], n: i64): List[i64] {
  rs.case[i64] {
    Nil => Nil,
    Cons(r, rs2) => succs(r / n, r % n, es, n, compose(rs2, es, n))
  }
}

def closure(r: List[i64], es: List[i64], n: i64, len: i64): i64 {
  let c: List[i64] = compose(r, es, n);
  let r2: List[i64] = union_list(r, msort(c, length_list(c)));
  let len2: i64 = length_list(r2);
  if len2 == len {
    len
  } else {
    closure(r2, es, n, len2)
  }
}

def run(n: i64): i64 {
  let e: List[i64] = edges(0, n);
  let es: List[i64] = msort(e, length_list(e));
  closure(es, es, n, length_list(es))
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
