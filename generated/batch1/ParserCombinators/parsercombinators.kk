module parsercombinators

import std/os/env
import std/num/int64

type token
  Num(v: int64)
  Plus
  Times
  LParen
  RParen

// The fields of POk are in the order (rest, v): with (v: int64, rest) Koka 3.2.9
// produces a binary that corrupts the heap (mimalloc "corrupted free list entry").
type parse-result
  Fail
  POk(rest: list<token>, v: int64)

alias parser = list<token> -> div parse-result
alias fun1 = int64 -> div int64
alias fun2 = (int64, int64) -> div int64

val modulus = 1000000007.int64

fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

// Generate a random expression tree with n leaves from seed s and serialize it
// (right to left) onto the token list acc. The operands of `*` are parenthesized
// unless they are numbers.
fun gen(n: int64, s: int64, acc: list<token>): div list<token> {
  if n == 1.int64 then
    Cons(Num((s / 65536.int64) % 1000.int64), acc)
  else
    val k = 1.int64 + ((s / 16.int64) % (n - 1.int64))
    if ((s / 65536.int64) % 2.int64) == 0.int64 then
      gen(k, lcg(s), Cons(Plus, gen(n - k, lcg(s + 1.int64), acc)))
    else
      gen_paren(k, lcg(s), Cons(Times, gen_paren(n - k, lcg(s + 1.int64), acc)))
}

fun gen_paren(n: int64, s: int64, acc: list<token>): div list<token> {
  if n == 1.int64 then
    gen(n, s, acc)
  else
    Cons(LParen, gen(n, s, Cons(RParen, acc)))
}

fun token_code(t: token): int64 {
  match t
    Num(_) -> 0.int64
    Plus -> 1.int64
    Times -> 2.int64
    LParen -> 3.int64
    RParen -> 4.int64
}

// Primitive parsers

fun number(): parser {
  fn(ts)
    match ts
      Nil -> Fail
      Cons(t, rest) ->
        match t
          Num(v) -> POk(rest, v)
          Plus -> Fail
          Times -> Fail
          LParen -> Fail
          RParen -> Fail
}

fun symbol(code: int64): parser {
  fn(ts)
    match ts
      Nil -> Fail
      Cons(t, rest) ->
        if token_code(t) == code then POk(rest, 0.int64) else Fail
}

// Combinators

fun seq(p: parser, q: parser, f: fun2): parser {
  fn(ts)
    match p(ts)
      Fail -> Fail
      POk(rest1, a) ->
        match q(rest1)
          Fail -> Fail
          POk(rest2, b) -> POk(rest2, f(a, b))
}

fun alt(p: parser, q: parser): parser {
  fn(ts)
    match p(ts)
      Fail -> q(ts)
      POk(rest, v) -> POk(rest, v)
}

fun pmap(p: parser, f: fun1): parser {
  fn(ts)
    match p(ts)
      Fail -> Fail
      POk(rest, v) -> POk(rest, f(v))
}

fun many_loop(p: parser, f: fun2, acc: int64, ts: list<token>): div parse-result {
  match p(ts)
    Fail -> POk(ts, acc)
    POk(rest, v) -> many_loop(p, f, f(acc, v), rest)
}

// Zero or more repetitions of p, folding the results with f starting from z.
fun many(p: parser, z: int64, f: fun2): parser {
  fn(ts) many_loop(p, f, z, ts)
}

fun keep_left(): fun2 {
  fn(a, _b) a
}

fun keep_right(): fun2 {
  fn(_a, b) b
}

fun add_mod(): fun2 {
  fn(a, b) (a + b) % modulus
}

fun mul_mod(): fun2 {
  fn(a, b) (a * b) % modulus
}

// Grammar

// expr = term ('+' term)*
fun expr(): div parser {
  seq(term(), many(seq(symbol(1.int64), term(), keep_right()), 0.int64, add_mod()), add_mod())
}

// term = factor ('*' factor)*
fun term(): div parser {
  seq(factor(), many(seq(symbol(2.int64), factor(), keep_right()), 1.int64, mul_mod()), mul_mod())
}

// factor = num | '(' expr ')'
fun factor(): div parser {
  alt(
    pmap(number(), fn(x) x % modulus),
    seq(symbol(3.int64), seq(delayed_expr(), symbol(4.int64), keep_left()), keep_right()))
}

// The recursive reference to expr is delayed until parse time.
fun delayed_expr(): div parser {
  fn(ts) expr()(ts)
}

fun parse_all(ts: list<token>): div int64 {
  match expr()(ts)
    Fail -> -1.int64
    POk(rest, v) ->
      match rest
        Nil -> v
        Cons(_, _) -> -1.int64
}

fun loop(i: int64, n: int64, s: int64, acc: int64): div int64 {
  if i == 0.int64 then
    acc
  else
    val s1 = lcg(s)
    loop(i - 1.int64, n, s1, (acc + parse_all(gen(n, s1, Nil))) % modulus)
}

fun main_loop(iters: int64, m: int64, n: int64): <div, console> () {
  val res = loop(m, n, 42.int64, 0.int64)
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, m, n)
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val m = unjust(parse-int(unjust(head(tail(args))))).int64
  val n = unjust(parse-int(unjust(head(tail(tail(args)))))).int64
  main_loop(iters, m, n)
}
