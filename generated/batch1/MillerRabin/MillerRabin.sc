// Deterministic Miller-Rabin with the bases 2, 3, 5, 7 (correct below 3215031751).
// Counts the primes in [1000000000 - n, 1000000000). All moduli stay below 2^30,
// so every product in powmod and squarings stays below 2^60.
// Predicates return 1 (true) or 0 (false).
def powmod(b: i64, e: i64, m: i64): i64 {
  if e == 0 {
    1
  } else {
    let h: i64 = powmod((b * b) % m, e / 2, m);
    if (e % 2) == 1 {
      (b * h) % m
    } else {
      h
    }
  }
}

def odd_part(d: i64): i64 {
  if (d % 2) == 0 {
    odd_part(d / 2)
  } else {
    d
  }
}

def two_exponent(d: i64): i64 {
  if (d % 2) == 0 {
    1 + two_exponent(d / 2)
  } else {
    0
  }
}

// x != n - 1; square up to s more times looking for n - 1
def squarings(x: i64, s: i64, n: i64): i64 {
  if s == 0 {
    0
  } else {
    let y: i64 = (x * x) % n;
    if y == (n - 1) {
      1
    } else {
      squarings(y, s - 1, n)
    }
  }
}

// n - 1 = d * 2^s with d odd
def witness_ok(a: i64, d: i64, s: i64, n: i64): i64 {
  let b: i64 = a % n;
  if b == 0 {
    1
  } else {
    let x: i64 = powmod(b, d, n);
    if x == 1 {
      1
    } else {
      if x == (n - 1) {
        1
      } else {
        squarings(x, s - 1, n)
      }
    }
  }
}

def is_prime(n: i64): i64 {
  if n < 2 {
    0
  } else {
    if n < 4 {
      1
    } else {
      if (n % 2) == 0 {
        0
      } else {
        let d: i64 = odd_part(n - 1);
        let s: i64 = two_exponent(n - 1);
        if witness_ok(2, d, s, n) == 0 {
          0
        } else {
          if witness_ok(3, d, s, n) == 0 {
            0
          } else {
            if witness_ok(5, d, s, n) == 0 {
              0
            } else {
              witness_ok(7, d, s, n)
            }
          }
        }
      }
    }
  }
}

def count_loop(i: i64, hi: i64, acc: i64): i64 {
  if i < hi {
    count_loop(i + 1, hi, acc + is_prime(i))
  } else {
    acc
  }
}

def run(n: i64): i64 {
  let hi: i64 = 1000000000;
  count_loop(hi - n, hi, 0)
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
