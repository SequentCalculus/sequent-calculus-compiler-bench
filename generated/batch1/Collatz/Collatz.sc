// Chain length counts the terms including n and the final 1 (so len(1) = 1).
def chain_length(n: i64): i64 {
  if n == 1 {
    1
  } else {
    if (n % 2) == 0 {
      1 + chain_length(n / 2)
    } else {
      1 + chain_length((3 * n) + 1)
    }
  }
}

def search(i: i64, n: i64, best_start: i64, best_len: i64): i64 {
  if i < n {
    let len: i64 = chain_length(i);
    if best_len < len {
      search(i + 1, n, i, len)
    } else {
      search(i + 1, n, best_start, best_len)
    }
  } else {
    (best_start * 1000) + best_len
  }
}

def run(n: i64): i64 {
  search(1, n, 1, 1)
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
