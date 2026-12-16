data List[A] { Nil, Cons(a: A, as: List[A]) }
data Item { Item(weight: i64, value: i64) }

def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

// n items with weights 1..100 and values 1..1000, drawn from the LCG starting at `seed`.
def make_items(n: i64, seed: i64): List[Item] {
  if n == 0 {
    Nil
  } else {
    let x1: i64 = lcg(seed);
    let x2: i64 = lcg(x1);
    Cons(Item((x1 % 100) + 1, (x2 % 1000) + 1), make_items(n - 1, x2))
  }
}

def total_weight(items: List[Item], acc: i64): i64 {
  items.case[Item] {
    Nil => acc,
    Cons(item, rest) => item.case {
      Item(w, v) => total_weight(rest, acc + w)
    }
  }
}

def max_int(a: i64, b: i64): i64 {
  if a < b {
    b
  } else {
    a
  }
}

// Naive 0/1 knapsack: either skip the first item or (if it fits) take it.
def best(items: List[Item], cap: i64): i64 {
  items.case[Item] {
    Nil => 0,
    Cons(item, rest) => item.case {
      Item(w, v) =>
        let skip: i64 = best(rest, cap);
        if w <= cap {
          max_int(skip, v + best(rest, cap - w))
        } else {
          skip
        }
    }
  }
}

def run(n: i64): i64 {
  let items: List[Item] = make_items(n, 42);
  best(items, total_weight(items, 0) / 2)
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
