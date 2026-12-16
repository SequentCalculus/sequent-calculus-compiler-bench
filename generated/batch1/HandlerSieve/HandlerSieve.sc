data Bool { True, False }
codata Filter { is_prime(e: i64): Bool }

// Each prime i found wraps a new filter around `f` that rejects the multiples of i.
def primes(i: i64, n: i64, a: i64, f: Filter): i64 {
  if i > n {
    a
  } else {
    f.is_prime(i).case {
      True =>
        primes(i + 1, n, a + i, new { is_prime(e) =>
          if (e % i) == 0 {
            False
          } else {
            f.is_prime(e)
          }
        }),
      False => primes(i + 1, n, a, f)
    }
  }
}

def run(n: i64): i64 {
  primes(2, n, 0, new { is_prime(e) => True })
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
