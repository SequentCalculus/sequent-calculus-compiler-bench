module levenshtein

import std/os/env
import std/num/int64

// Edit distance of two sequences of length n over the alphabet 0..3 by the
// classic row-by-row DP; each row is an immutable list built from the previous one.
// Pair p in [0, k) uses the LCG seeds 42 + p and 4242 + p (the symbol drawn from
// state x is (x / 65536) % 4); the result is the sum of the k distances.
fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

fun make_seq(n: int64, x: int64): div list<int64> {
  if n == 0.int64 then
    Nil
  else
    val y = lcg(x)
    Cons((y / 65536.int64) % 4.int64, make_seq(n - 1.int64, y))
}

fun init_row(j: int64, n: int64): div list<int64> {
  if n < j then Nil else Cons(j, init_row(j + 1.int64, n))
}

fun cost(a: int64, b: int64): int64 {
  if a == b then 0.int64 else 1.int64
}

// diag = prev[j - 1], ups = prev[j..], left = cur[j - 1]
fun row_loop(a: int64, bs: list<int64>, diag: int64, ups: list<int64>, left: int64): list<int64> {
  match bs
    Nil -> Nil
    Cons(b, bs2) ->
      match ups
        Nil -> Nil
        Cons(up, ups2) ->
          val c = min(min(up + 1.int64, left + 1.int64), diag + cost(a, b))
          Cons(c, row_loop(a, bs2, up, ups2, c))
}

fun next_row(a: int64, bs: list<int64>, prev: list<int64>, i: int64): list<int64> {
  match prev
    Nil -> Nil
    Cons(p0, ps) -> Cons(i, row_loop(a, bs, p0, ps, i))
}

fun last_elem(l: list<int64>): int64 {
  match l
    Nil -> -1.int64
    Cons(x, Nil) -> x
    Cons(_, xs) -> last_elem(xs)
}

fun rows(as_: list<int64>, bs: list<int64>, prev: list<int64>, i: int64): int64 {
  match as_
    Nil -> last_elem(prev)
    Cons(a, as2) -> rows(as2, bs, next_row(a, bs, prev, i), i + 1.int64)
}

fun distance(as_: list<int64>, bs: list<int64>, n: int64): div int64 {
  rows(as_, bs, init_row(0.int64, n), 1.int64)
}

fun pairs_loop(p: int64, k: int64, n: int64, acc: int64): div int64 {
  if p < k then
    val as_ = make_seq(n, 42.int64 + p)
    val bs = make_seq(n, 4242.int64 + p)
    pairs_loop(p + 1.int64, k, n, acc + distance(as_, bs, n))
  else
    acc
}

fun run(n: int64, k: int64): div int64 {
  pairs_loop(0.int64, k, n, 0.int64)
}

fun main_loop(iters: int64, n: int64, k: int64): <div, console> () {
  val res = run(n, k)
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, n, k)
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val n = unjust(parse-int(unjust(head(tail(args))))).int64
  val k = unjust(parse-int(unjust(head(tail(tail(args)))))).int64
  main_loop(iters, n, k)
}
