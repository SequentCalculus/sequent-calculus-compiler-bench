data Pair { P(value: i64, state: i64) }
// A state monad over an i64 state.
codata State { run(s: i64): Pair }
codata Kont { apply(v: i64): State }

def ret(v: i64): State {
  new { run(s) => P(v, s) }
}

def bind(m: State, f: Kont): State {
  new { run(s) => m.run(s).case { P(v, s2) => f.apply(v).run(s2) } }
}

def get(): State {
  new { run(s) => P(s, s) }
}

def put(x: i64): State {
  new { run(s) => P(0, x) }
}

// for i = 1..n: get s; put ((s * 31) + i) % 1000000007
def loop(i: i64, n: i64): State {
  if i > n {
    ret(0)
  } else {
    bind(get(), new { apply(s) =>
      bind(put(((s * 31) + i) % 1000000007), new { apply(u) => loop(i + 1, n) })
    })
  }
}

def run_loop(n: i64): i64 {
  loop(1, n).run(0).case { P(v, s) => s }
}

def main_loop(iters: i64, n: i64): i64 {
  let res: i64 = run_loop(n);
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
