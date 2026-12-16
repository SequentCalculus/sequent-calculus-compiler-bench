// Richard Bird's Sudoku solver ("Functional Pearl: A program to solve Sudoku", JFP 2006).
// A matrix is a list of rows; the choices matrix holds a list of candidate digits per cell.
data List[A] { Nil, Cons(a: A, as: List[A]) }
data Bool { True, False }

// ---- puzzles (81 cells, 0 = blank) ----

def row(a: i64, b: i64, c: i64, d: i64, e: i64, f: i64, g: i64, h: i64, i: i64, rest: List[i64]): List[i64] {
  Cons(a, Cons(b, Cons(c, Cons(d, Cons(e, Cons(f, Cons(g, Cons(h, Cons(i, rest)))))))))
}

// Example puzzle from the Wikipedia article "Sudoku" (public domain).
def puzzle1(): List[i64] {
  row(5, 3, 0, 0, 7, 0, 0, 0, 0,
  row(6, 0, 0, 1, 9, 5, 0, 0, 0,
  row(0, 9, 8, 0, 0, 0, 0, 6, 0,
  row(8, 0, 0, 0, 6, 0, 0, 0, 3,
  row(4, 0, 0, 8, 0, 3, 0, 0, 1,
  row(7, 0, 0, 0, 2, 0, 0, 0, 6,
  row(0, 6, 0, 0, 0, 0, 2, 8, 0,
  row(0, 0, 0, 4, 1, 9, 0, 0, 5,
  row(0, 0, 0, 0, 8, 0, 0, 7, 9, Nil)))))))))
}

// Project Euler problem 96, grid 01 (also the first example in Norvig's "Solving Every Sudoku Puzzle").
def puzzle2(): List[i64] {
  row(0, 0, 3, 0, 2, 0, 6, 0, 0,
  row(9, 0, 0, 3, 0, 5, 0, 0, 1,
  row(0, 0, 1, 8, 0, 6, 4, 0, 0,
  row(0, 0, 8, 1, 0, 2, 9, 0, 0,
  row(7, 0, 0, 0, 0, 0, 0, 0, 8,
  row(0, 0, 6, 7, 0, 8, 2, 0, 0,
  row(0, 0, 2, 6, 0, 9, 5, 0, 0,
  row(8, 0, 0, 2, 0, 3, 0, 0, 9,
  row(0, 0, 5, 0, 1, 0, 3, 0, 0, Nil)))))))))
}

// First puzzle of the "top95" collection (the second example in Norvig's essay).
def puzzle3(): List[i64] {
  row(4, 0, 0, 0, 0, 0, 8, 0, 5,
  row(0, 3, 0, 0, 0, 0, 0, 0, 0,
  row(0, 0, 0, 7, 0, 0, 0, 0, 0,
  row(0, 2, 0, 0, 0, 0, 0, 6, 0,
  row(0, 0, 0, 0, 8, 0, 4, 0, 0,
  row(0, 0, 0, 0, 1, 0, 0, 0, 0,
  row(0, 0, 0, 6, 0, 3, 0, 7, 0,
  row(5, 0, 0, 2, 0, 0, 0, 0, 0,
  row(1, 0, 4, 0, 0, 0, 0, 0, 0, Nil)))))))))
}

def puzzles(): List[List[i64]] {
  Cons(puzzle1(), Cons(puzzle2(), Cons(puzzle3(), Nil)))
}

// Renames the digits (d -> ((d + r) % 9) + 1) so that every repetition r solves a different
// but equally hard puzzle.
def relabel(p: List[i64], r: i64): List[i64] {
  p.case[i64] {
    Nil => Nil,
    Cons(d, ds) =>
      if d == 0 {
        Cons(0, relabel(ds, r))
      } else {
        Cons(((d + r) % 9) + 1, relabel(ds, r))
      }
  }
}

// ---- generic list functions ----

def take_n[A+](l: List[A], k: i64): List[A] {
  if k == 0 {
    Nil
  } else {
    l.case[A] {
      Nil => Nil,
      Cons(x, xs) => Cons(x, take_n[A](xs, k - 1))
    }
  }
}

def drop_n[A+](l: List[A], k: i64): List[A] {
  if k == 0 {
    l
  } else {
    l.case[A] {
      Nil => Nil,
      Cons(x, xs) => drop_n[A](xs, k - 1)
    }
  }
}

def append_list[A+](l1: List[A], l2: List[A]): List[A] {
  l1.case[A] {
    Nil => l2,
    Cons(x, xs) => Cons(x, append_list[A](xs, l2))
  }
}

def concat_all[A+](l: List[List[A]]): List[A] {
  l.case[List[A]] {
    Nil => Nil,
    Cons(x, xs) => append_list[A](x, concat_all[A](xs))
  }
}

def map_concat[A+](l: List[List[List[A]]]): List[List[A]] {
  l.case[List[List[A]]] {
    Nil => Nil,
    Cons(x, xs) => Cons(concat_all[A](x), map_concat[A](xs))
  }
}

def chop[A+](k: i64, l: List[A]): List[List[A]] {
  l.case[A] {
    Nil => Nil,
    Cons(x, xs) => Cons(take_n[A](l, k), chop[A](k, drop_n[A](l, k)))
  }
}

def map_chop[A+](k: i64, l: List[List[A]]): List[List[List[A]]] {
  l.case[List[A]] {
    Nil => Nil,
    Cons(x, xs) => Cons(chop[A](k, x), map_chop[A](k, xs))
  }
}

// ---- rows, columns and boxes ----

def singletons[A+](l: List[A]): List[List[A]] {
  l.case[A] {
    Nil => Nil,
    Cons(x, xs) => Cons(Cons(x, Nil), singletons[A](xs))
  }
}

def zip_cons[A+](l: List[A], m: List[List[A]]): List[List[A]] {
  l.case[A] {
    Nil => Nil,
    Cons(x, xs) => m.case[List[A]] {
      Nil => Nil,
      Cons(r, rs) => Cons(Cons(x, r), zip_cons[A](xs, rs))
    }
  }
}

def cols[A+](m: List[List[A]]): List[List[A]] {
  m.case[List[A]] {
    Nil => Nil,
    Cons(xs, xss) => xss.case[List[A]] {
      Nil => singletons[A](xs),
      Cons(ys, yss) => zip_cons[A](xs, cols[A](xss))
    }
  }
}

def map_cols[A+](l: List[List[List[A]]]): List[List[List[A]]] {
  l.case[List[List[A]]] {
    Nil => Nil,
    Cons(x, xs) => Cons(cols[A](x), map_cols[A](xs))
  }
}

// boxs = unpack . map cols . pack
def boxs[A+](m: List[List[A]]): List[List[A]] {
  map_concat[A](concat_all[List[List[A]]](map_cols[List[A]](chop[List[List[A]]](3, map_chop[A](3, m)))))
}

// ---- choices and pruning ----

def digits_from(i: i64): List[i64] {
  if 9 < i {
    Nil
  } else {
    Cons(i, digits_from(i + 1))
  }
}

def choice_row(r: List[i64]): List[List[i64]] {
  r.case[i64] {
    Nil => Nil,
    Cons(d, ds) =>
      if d == 0 {
        Cons(digits_from(1), choice_row(ds))
      } else {
        Cons(Cons(d, Nil), choice_row(ds))
      }
  }
}

def choices(g: List[List[i64]]): List[List[List[i64]]] {
  g.case[List[i64]] {
    Nil => Nil,
    Cons(r, rs) => Cons(choice_row(r), choices(rs))
  }
}

// The digits of the fixed (singleton) cells of a row.
def singles(r: List[List[i64]]): List[i64] {
  r.case[List[i64]] {
    Nil => Nil,
    Cons(c, cs) => c.case[i64] {
      Nil => singles(cs),
      Cons(d, ds) => ds.case[i64] {
        Nil => Cons(d, singles(cs)),
        Cons(e, es) => singles(cs)
      }
    }
  }
}

def remove_one(y: i64, xs: List[i64]): List[i64] {
  xs.case[i64] {
    Nil => Nil,
    Cons(x, rest) =>
      if x == y {
        rest
      } else {
        Cons(x, remove_one(y, rest))
      }
  }
}

// xs \\ ys
def diff(xs: List[i64], ys: List[i64]): List[i64] {
  ys.case[i64] {
    Nil => xs,
    Cons(y, rest) => diff(remove_one(y, xs), rest)
  }
}

def minus(xs: List[i64], ys: List[i64]): List[i64] {
  xs.case[i64] {
    Nil => diff(xs, ys),
    Cons(x, rest) => rest.case[i64] {
      Nil => xs,
      Cons(z, zs) => diff(xs, ys)
    }
  }
}

def reduce_with(r: List[List[i64]], s: List[i64]): List[List[i64]] {
  r.case[List[i64]] {
    Nil => Nil,
    Cons(c, cs) => Cons(minus(c, s), reduce_with(cs, s))
  }
}

def reduce_row(r: List[List[i64]]): List[List[i64]] {
  reduce_with(r, singles(r))
}

def map_reduce(m: List[List[List[i64]]]): List[List[List[i64]]] {
  m.case[List[List[i64]]] {
    Nil => Nil,
    Cons(r, rs) => Cons(reduce_row(r), map_reduce(rs))
  }
}

// prune = pruneBy boxs . pruneBy cols . pruneBy rows, with pruneBy f = f . map reduce . f
def prune(m: List[List[List[i64]]]): List[List[List[i64]]] {
  let m1: List[List[List[i64]]] = map_reduce(m);
  let m2: List[List[List[i64]]] = cols[List[i64]](map_reduce(cols[List[i64]](m1)));
  boxs[List[i64]](map_reduce(boxs[List[i64]](m2)))
}

// ---- search ----

def is_member(x: i64, l: List[i64]): Bool {
  l.case[i64] {
    Nil => False,
    Cons(y, ys) =>
      if x == y {
        True
      } else {
        is_member(x, ys)
      }
  }
}

def nodups(l: List[i64]): Bool {
  l.case[i64] {
    Nil => True,
    Cons(x, xs) => is_member(x, xs).case {
      True => False,
      False => nodups(xs)
    }
  }
}

def all_consistent(m: List[List[List[i64]]]): Bool {
  m.case[List[List[i64]]] {
    Nil => True,
    Cons(r, rs) => nodups(singles(r)).case {
      True => all_consistent(rs),
      False => False
    }
  }
}

def safe(m: List[List[List[i64]]]): Bool {
  all_consistent(m).case {
    True => all_consistent(cols[List[i64]](m)).case {
      True => all_consistent(boxs[List[i64]](m)),
      False => False
    },
    False => False
  }
}

def void_row(r: List[List[i64]]): Bool {
  r.case[List[i64]] {
    Nil => False,
    Cons(c, cs) => c.case[i64] {
      Nil => True,
      Cons(d, ds) => void_row(cs)
    }
  }
}

def is_void(m: List[List[List[i64]]]): Bool {
  m.case[List[List[i64]]] {
    Nil => False,
    Cons(r, rs) => void_row(r).case {
      True => True,
      False => is_void(rs)
    }
  }
}

def blocked(m: List[List[List[i64]]]): Bool {
  is_void(m).case {
    True => True,
    False => safe(m).case {
      True => False,
      False => True
    }
  }
}

def len(l: List[i64]): i64 {
  l.case[i64] {
    Nil => 0,
    Cons(x, xs) => 1 + len(xs)
  }
}

def complete_row(r: List[List[i64]]): Bool {
  r.case[List[i64]] {
    Nil => True,
    Cons(c, cs) =>
      if len(c) == 1 {
        complete_row(cs)
      } else {
        False
      }
  }
}

def complete(m: List[List[List[i64]]]): Bool {
  m.case[List[List[i64]]] {
    Nil => True,
    Cons(r, rs) => complete_row(r).case {
      True => complete(rs),
      False => False
    }
  }
}

// minimum (filter (/= 1) (map length (concat m))), starting from acc
def min_count_row(r: List[List[i64]], acc: i64): i64 {
  r.case[List[i64]] {
    Nil => acc,
    Cons(c, cs) =>
      let n: i64 = len(c);
      if n == 1 {
        min_count_row(cs, acc)
      } else {
        if n < acc {
          min_count_row(cs, n)
        } else {
          min_count_row(cs, acc)
        }
      }
  }
}

def min_count(m: List[List[List[i64]]], acc: i64): i64 {
  m.case[List[List[i64]]] {
    Nil => acc,
    Cons(r, rs) => min_count(rs, min_count_row(r, acc))
  }
}

def has_best(r: List[List[i64]], n: i64): Bool {
  r.case[List[i64]] {
    Nil => False,
    Cons(c, cs) =>
      if len(c) == n {
        True
      } else {
        has_best(cs, n)
      }
  }
}

def cons_each[A+](x: A, l: List[List[A]]): List[List[A]] {
  l.case[List[A]] {
    Nil => Nil,
    Cons(y, ys) => Cons(Cons(x, y), cons_each[A](x, ys))
  }
}

// One row per candidate digit d of the cell: [d] : rest
def fix_cell(ds: List[i64], rest: List[List[i64]]): List[List[List[i64]]] {
  ds.case[i64] {
    Nil => Nil,
    Cons(d, more) => Cons(Cons(Cons(d, Nil), rest), fix_cell(more, rest))
  }
}

def expand_row(r: List[List[i64]], n: i64): List[List[List[i64]]] {
  r.case[List[i64]] {
    Nil => Nil,
    Cons(c, cs) =>
      if len(c) == n {
        fix_cell(c, cs)
      } else {
        cons_each[List[i64]](c, expand_row(cs, n))
      }
  }
}

// One list per element x of l: x : rest
def with_tail[A+](l: List[A], rest: List[A]): List[List[A]] {
  l.case[A] {
    Nil => Nil,
    Cons(x, xs) => Cons(Cons(x, rest), with_tail[A](xs, rest))
  }
}

def expand_rows(m: List[List[List[i64]]], n: i64): List[List[List[List[i64]]]] {
  m.case[List[List[i64]]] {
    Nil => Nil,
    Cons(r, rs) => has_best(r, n).case {
      True => with_tail[List[List[i64]]](expand_row(r, n), rs),
      False => cons_each[List[List[i64]]](r, expand_rows(rs, n))
    }
  }
}

// Expand the first cell with the fewest (> 1) choices.
def expand(m: List[List[List[i64]]]): List[List[List[List[i64]]]] {
  expand_rows(m, min_count(m, 10))
}

def collapse_row(r: List[List[i64]]): List[i64] {
  r.case[List[i64]] {
    Nil => Nil,
    Cons(c, cs) => c.case[i64] {
      Nil => Cons(0, collapse_row(cs)),
      Cons(d, ds) => Cons(d, collapse_row(cs))
    }
  }
}

def collapse(m: List[List[List[i64]]]): List[List[i64]] {
  m.case[List[List[i64]]] {
    Nil => Nil,
    Cons(r, rs) => Cons(collapse_row(r), collapse(rs))
  }
}

def search(m: List[List[List[i64]]]): List[List[List[i64]]] {
  blocked(m).case {
    True => Nil,
    False => complete(m).case {
      True => Cons(collapse(m), Nil),
      False => search_each(expand(m))
    }
  }
}

def search_each(ms: List[List[List[List[i64]]]]): List[List[List[i64]]] {
  ms.case[List[List[List[i64]]]] {
    Nil => Nil,
    Cons(m, rest) => append_list[List[List[i64]]](search(prune(m)), search_each(rest))
  }
}

def solve(g: List[List[i64]]): List[List[List[i64]]] {
  search(prune(choices(g)))
}

// ---- benchmark driver ----

def checksum_row(r: List[i64], acc: i64): i64 {
  r.case[i64] {
    Nil => acc,
    Cons(d, ds) => checksum_row(ds, ((acc * 31) + d) % 1000000007)
  }
}

def checksum_grid(g: List[List[i64]], acc: i64): i64 {
  g.case[List[i64]] {
    Nil => acc,
    Cons(r, rs) => checksum_grid(rs, checksum_row(r, acc))
  }
}

def checksum_grids(gs: List[List[List[i64]]], acc: i64): i64 {
  gs.case[List[List[i64]]] {
    Nil => acc,
    Cons(g, rest) => checksum_grids(rest, checksum_grid(g, acc))
  }
}

def solve_all(ps: List[List[i64]], r: i64, acc: i64): i64 {
  ps.case[List[i64]] {
    Nil => acc,
    Cons(p, rest) => solve_all(rest, r, checksum_grids(solve(chop[i64](9, relabel(p, r))), acc))
  }
}

def run_loop(r: i64, n: i64, ps: List[List[i64]], acc: i64): i64 {
  if n < r {
    acc
  } else {
    run_loop(r + 1, n, ps, solve_all(ps, r, acc))
  }
}

def run(n: i64): i64 {
  run_loop(1, n, puzzles(), 0)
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
