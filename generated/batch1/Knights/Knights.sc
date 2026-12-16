data Bool { True, False }
data List[A] { Nil, Cons(a: A, as: List[A]) }
data Pos { Pos(x: i64, y: i64) }
data Scored { Scored(d: i64, p: Pos) }
data Tour { NoTour, Found(t: List[Pos]) }

// the knight moves in a fixed order (used to break ties)
def moves(): List[Pos] {
  Cons(Pos(1, 2), Cons(Pos(2, 1), Cons(Pos(2, -1), Cons(Pos(1, -2),
  Cons(Pos(-1, -2), Cons(Pos(-2, -1), Cons(Pos(-2, 1), Cons(Pos(-1, 2), Nil))))))))
}

def member(x: i64, y: i64, l: List[Pos]): Bool {
  l.case[Pos] {
    Nil => False,
    Cons(p, ps) => p.case {
      Pos(px, py) =>
        if px == x {
          if py == y {
            True
          } else {
            member(x, y, ps)
          }
        } else {
          member(x, y, ps)
        }
    }
  }
}

def on_board(n: i64, x: i64, y: i64): Bool {
  if x < 1 {
    False
  } else {
    if y < 1 {
      False
    } else {
      if n < x {
        False
      } else {
        if n < y {
          False
        } else {
          True
        }
      }
    }
  }
}

// unvisited squares reachable from (x, y), in move order
def candidates(n: i64, x: i64, y: i64, ms: List[Pos], visited: List[Pos]): List[Pos] {
  ms.case[Pos] {
    Nil => Nil,
    Cons(m, rest) => m.case {
      Pos(dx, dy) =>
        let qx: i64 = x + dx;
        let qy: i64 = y + dy;
        on_board(n, qx, qy).case {
          True => member(qx, qy, visited).case {
            True => candidates(n, x, y, rest, visited),
            False => Cons(Pos(qx, qy), candidates(n, x, y, rest, visited))
          },
          False => candidates(n, x, y, rest, visited)
        }
    }
  }
}

def length(l: List[Pos]): i64 {
  l.case[Pos] {
    Nil => 0,
    Cons(p, ps) => 1 + length(ps)
  }
}

// number of onward moves from q
def degree(n: i64, q: Pos, visited: List[Pos]): i64 {
  q.case {
    Pos(x, y) => length(candidates(n, x, y, moves(), visited))
  }
}

// stable insertion by degree
def insert(s: Scored, l: List[Scored]): List[Scored] {
  l.case[Scored] {
    Nil => Cons(s, Nil),
    Cons(h, t) => s.case {
      Scored(ds, ps) => h.case {
        Scored(dh, ph) =>
          if dh <= ds {
            Cons(h, insert(s, t))
          } else {
            Cons(s, l)
          }
      }
    }
  }
}

def sort_loop(n: i64, cs: List[Pos], visited: List[Pos], acc: List[Scored]): List[Scored] {
  cs.case[Pos] {
    Nil => acc,
    Cons(q, qs) => sort_loop(n, qs, visited, insert(Scored(degree(n, q, visited), q), acc))
  }
}

// Warnsdorff ordering of the next squares
def next_moves(n: i64, p: Pos, visited: List[Pos]): List[Scored] {
  p.case {
    Pos(x, y) => sort_loop(n, candidates(n, x, y, moves(), visited), visited, Nil)
  }
}

def try_moves(n: i64, l: List[Scored], visited: List[Pos], count: i64): Tour {
  l.case[Scored] {
    Nil => NoTour,
    Cons(s, rest) => s.case {
      Scored(d, q) => dfs(n, q, Cons(q, visited), count + 1).case {
        NoTour => try_moves(n, rest, visited, count),
        Found(t) => Found(t)
      }
    }
  }
}

// depth-first search with backtracking; visited is the path in reverse order
def dfs(n: i64, p: Pos, visited: List[Pos], count: i64): Tour {
  if count == (n * n) {
    Found(visited)
  } else {
    try_moves(n, next_moves(n, p, visited), visited, count)
  }
}

def rev_loop(l: List[Pos], acc: List[Pos]): List[Pos] {
  l.case[Pos] {
    Nil => acc,
    Cons(p, ps) => rev_loop(ps, Cons(p, acc))
  }
}

def checksum(n: i64, l: List[Pos], acc: i64): i64 {
  l.case[Pos] {
    Nil => acc,
    Cons(p, ps) => p.case {
      Pos(x, y) => checksum(n, ps, ((acc * 31) + ((x * n) + y)) % 1000000007)
    }
  }
}

def knights(n: i64): i64 {
  let start: Pos = Pos(1, 1);
  dfs(n, start, Cons(start, Nil), 1).case {
    NoTour => 0,
    Found(t) => checksum(n, rev_loop(t, Nil), 0)
  }
}

def main_loop(iters: i64, n: i64): i64 {
  let res: i64 = knights(n);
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
