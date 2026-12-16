data Read { R(c: i64, next: Feeder) }
codata Feeder { read(s: i64): Read }

def dollar(): i64 {
  36
}

def newline(): i64 {
  10
}

// The input: line i (1..n) consists of i dollars followed by a newline.
// The feeder is in line i with j dollars left; at the end of the input it stops by jumping to `k`
// with the sum `s` accumulated so far.
def feeder(n: i64, i: i64, j: i64, k: cns i64): Feeder {
  new { read(s) =>
    if i > n {
      goto k (s)
    } else {
      if j == 0 {
        R(newline(), feeder(n, i + 1, i + 1, k))
      } else {
        R(dollar(), feeder(n, i, j - 1, k))
      }
    }
  }
}

// `a` counts the dollars of the current line; at a newline the count is emitted into the sum `s`.
def parse(a: i64, s: i64, f: Feeder): i64 {
  f.read(s).case {
    R(c, next) =>
      if c == dollar() {
        parse(a + 1, s, next)
      } else {
        if c == newline() {
          parse(0, s + a, next)
        } else {
          s
        }
      }
  }
}

def run(n: i64): i64 {
  label k { parse(0, 0, feeder(n, 1, 1, k)) }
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
