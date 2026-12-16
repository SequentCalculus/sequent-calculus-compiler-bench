data List[A] { Nil, Cons(a: A, as: List[A]) }
data Token { Num(v: i64), Plus, Times, LParen, RParen }
data Result { Fail, Ok(v: i64, rest: List[Token]) }
codata Parser { parse(ts: List[Token]): Result }
codata Fun { apply(x: i64): i64 }
codata Fun2 { apply2(x: i64, y: i64): i64 }

def modulus(): i64 {
  1000000007
}

def lcg(x: i64): i64 {
  ((x * 1103515245) + 12345) % 2147483648
}

// Generate a random expression tree with n leaves from seed s and serialize it
// (right to left) onto the token list acc. The operands of `*` are parenthesized
// unless they are numbers.
def gen(n: i64, s: i64, acc: List[Token]): List[Token] {
  if n == 1 {
    Cons(Num((s / 65536) % 1000), acc)
  } else {
    let k: i64 = 1 + ((s / 16) % (n - 1));
    if ((s / 65536) % 2) == 0 {
      gen(k, lcg(s), Cons(Plus, gen(n - k, lcg(s + 1), acc)))
    } else {
      gen_paren(k, lcg(s), Cons(Times, gen_paren(n - k, lcg(s + 1), acc)))
    }
  }
}

def gen_paren(n: i64, s: i64, acc: List[Token]): List[Token] {
  if n == 1 {
    gen(n, s, acc)
  } else {
    Cons(LParen, gen(n, s, Cons(RParen, acc)))
  }
}

def token_code(t: Token): i64 {
  t.case {
    Num(v) => 0,
    Plus => 1,
    Times => 2,
    LParen => 3,
    RParen => 4
  }
}

// Primitive parsers

def number(): Parser {
  new { parse(ts) =>
    ts.case[Token] {
      Nil => Fail,
      Cons(t, rest) =>
        t.case {
          Num(v) => Ok(v, rest),
          Plus => Fail,
          Times => Fail,
          LParen => Fail,
          RParen => Fail
        }
    }
  }
}

def symbol(code: i64): Parser {
  new { parse(ts) =>
    ts.case[Token] {
      Nil => Fail,
      Cons(t, rest) =>
        if token_code(t) == code {
          Ok(0, rest)
        } else {
          Fail
        }
    }
  }
}

// Combinators

def seq(p: Parser, q: Parser, f: Fun2): Parser {
  new { parse(ts) =>
    p.parse(ts).case {
      Fail => Fail,
      Ok(a, rest1) =>
        q.parse(rest1).case {
          Fail => Fail,
          Ok(b, rest2) => Ok(f.apply2(a, b), rest2)
        }
    }
  }
}

def alt(p: Parser, q: Parser): Parser {
  new { parse(ts) =>
    p.parse(ts).case {
      Fail => q.parse(ts),
      Ok(v, rest) => Ok(v, rest)
    }
  }
}

def map(p: Parser, f: Fun): Parser {
  new { parse(ts) =>
    p.parse(ts).case {
      Fail => Fail,
      Ok(v, rest) => Ok(f.apply(v), rest)
    }
  }
}

def many_loop(p: Parser, f: Fun2, acc: i64, ts: List[Token]): Result {
  p.parse(ts).case {
    Fail => Ok(acc, ts),
    Ok(v, rest) => many_loop(p, f, f.apply2(acc, v), rest)
  }
}

// Zero or more repetitions of p, folding the results with f starting from z.
def many(p: Parser, z: i64, f: Fun2): Parser {
  new { parse(ts) => many_loop(p, f, z, ts) }
}

def keep_left(): Fun2 {
  new { apply2(a, b) => a }
}

def keep_right(): Fun2 {
  new { apply2(a, b) => b }
}

def add_mod(): Fun2 {
  new { apply2(a, b) => (a + b) % modulus() }
}

def mul_mod(): Fun2 {
  new { apply2(a, b) => (a * b) % modulus() }
}

// Grammar

// expr = term ('+' term)*
def expr(): Parser {
  seq(term(), many(seq(symbol(1), term(), keep_right()), 0, add_mod()), add_mod())
}

// term = factor ('*' factor)*
def term(): Parser {
  seq(factor(), many(seq(symbol(2), factor(), keep_right()), 1, mul_mod()), mul_mod())
}

// factor = num | '(' expr ')'
def factor(): Parser {
  alt(
    map(number(), new { apply(x) => x % modulus() }),
    seq(symbol(3), seq(delayed_expr(), symbol(4), keep_left()), keep_right()))
}

// The recursive reference to expr is delayed until parse time.
def delayed_expr(): Parser {
  new { parse(ts) => expr().parse(ts) }
}

def parse_all(ts: List[Token]): i64 {
  expr().parse(ts).case {
    Fail => -1,
    Ok(v, rest) =>
      rest.case[Token] {
        Nil => v,
        Cons(t, ts2) => -1
      }
  }
}

def loop(i: i64, n: i64, s: i64, acc: i64): i64 {
  if i == 0 {
    acc
  } else {
    let s1: i64 = lcg(s);
    loop(i - 1, n, s1, (acc + parse_all(gen(n, s1, Nil))) % modulus())
  }
}

def main_loop(iters: i64, m: i64, n: i64): i64 {
  let res: i64 = loop(m, n, 42, 0);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, m, n)
  }
}

def main(iters: i64, m: i64, n: i64): i64 {
  main_loop(iters, m, n)
}
