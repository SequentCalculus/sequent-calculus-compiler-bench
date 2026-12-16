// Backtracking with two continuations: the success continuation receives the chosen value and
// the failure continuation, which resumes the search with the remaining choices. Results of all
// successful branches are summed modulo 1000000007.
codata Fk { fail(): i64 }
codata Sk { succeed(v: i64, fk: Fk): i64 }

// Nondeterministically choose a number from n down to 1.
def choice(n: i64, sk: Sk, fk: Fk): i64 {
  if n < 1 {
    fk.fail()
  } else {
    sk.succeed(n, new { fail() => choice(n - 1, sk, fk) })
  }
}

def hash(i: i64, j: i64, k: i64): i64 {
  ((53 * i) + ((2809 * j) + (148877 * k))) % 1000000007
}

def triple(n: i64, s: i64, fk: Fk): i64 {
  choice(n, new { succeed(i, fk1) =>
    choice(i - 1, new { succeed(j, fk2) =>
      choice(j - 1, new { succeed(k, fk3) =>
        if (i + (j + k)) == s {
          (hash(i, j, k) + (fk3.fail())) % 1000000007
        } else {
          fk3.fail()
        }
      }, fk2)
    }, fk1)
  }, fk)
}

def run(n: i64, s: i64): i64 {
  triple(n, s, new { fail() => 0 })
}

def main_loop(iters: i64, n: i64, s: i64): i64 {
  let res: i64 = run(n, s);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, n, s)
  }
}

def main(iters: i64, n: i64, s: i64): i64 {
  main_loop(iters, n, s)
}
