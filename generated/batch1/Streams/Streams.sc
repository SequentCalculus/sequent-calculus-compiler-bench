data Bool { True, False }
// Infinite streams; they are not memoized, so every `uncons` recomputes its result.
// (A stream is observed through a single `uncons` returning data instead of separate `head` and
// `tail` destructors: codata is call-by-name in Fun, so passing `s.tail()` around would build ever
// longer unevaluated chains and make the program polynomially slower than the other languages.)
data Cell { SCons(hd: i64, tl: Stream) }
codata Stream { uncons(): Cell }
codata Fun { apply(x: i64): i64 }
codata Fun2 { apply2(x: i64, y: i64): i64 }
codata Pred { test(x: i64): Bool }

def nats(i: i64): Stream {
  new { uncons() => SCons(i, nats(i + 1)) }
}

def map_stream(f: Fun, s: Stream): Stream {
  new {
    uncons() =>
      s.uncons().case {
        SCons(x, rest) => SCons(f.apply(x), map_stream(f, rest))
      }
  }
}

def filter_cell(p: Pred, c: Cell): Cell {
  c.case {
    SCons(x, rest) =>
      p.test(x).case {
        True => SCons(x, filter_stream(p, rest)),
        False => filter_cell(p, rest.uncons())
      }
  }
}

def filter_stream(p: Pred, s: Stream): Stream {
  new { uncons() => filter_cell(p, s.uncons()) }
}

def zip_with(f: Fun2, s1: Stream, s2: Stream): Stream {
  new {
    uncons() =>
      s1.uncons().case {
        SCons(x, rest1) =>
          s2.uncons().case {
            SCons(y, rest2) => SCons(f.apply2(x, y), zip_with(f, rest1, rest2))
          }
      }
  }
}

// Sum of the first n elements of s, modulo 1000000007.
def sum_take(n: i64, s: Stream, acc: i64): i64 {
  if n == 0 {
    acc
  } else {
    s.uncons().case {
      SCons(x, rest) => sum_take(n - 1, rest, (acc + x) % 1000000007)
    }
  }
}

def run(n: i64): i64 {
  let s1: Stream = map_stream(new { apply(x) => (x * x) % 1000 }, nats(0));
  let s2: Stream = filter_stream(new { test(x) => if (x % 3) == 0 { False } else { True } }, nats(0));
  let s3: Stream = zip_with(new { apply2(x, y) => x + y }, s1, s2);
  sum_take(n, s3, 0)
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
