data List[A] { Nil, Cons(a: A, as: List[A]) }
data Coin { Coin(value: i64, quantity: i64) }

def coins(): List[Coin] {
  Cons(Coin(250, 55),
    Cons(Coin(100, 88),
      Cons(Coin(25, 88),
        Cons(Coin(10, 99),
          Cons(Coin(5, 122),
            Cons(Coin(1, 177), Nil))))))
}

def pay(v: i64, cs: List[Coin]): i64 {
  if v == 0 {
    1
  } else {
    cs.case[Coin] {
      Nil => 0,
      Cons(coin, rest) =>
        coin.case {
          Coin(c, q) =>
            if v < c {
              pay(v, rest)
            } else {
              let left: i64 =
                if q == 1 {
                  pay(v - c, rest)
                } else {
                  pay(v - c, Cons(Coin(c, q - 1), rest))
                };
              left + pay(v, rest)
            }
        }
    }
  }
}

def run(v: i64): i64 {
  pay(v, coins())
}

def main_loop(iters: i64, v: i64): i64 {
  let res: i64 = run(v);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, v)
  }
}

def main(iters: i64, v: i64): i64 {
  main_loop(iters, v)
}
