module fannkuch

import std/os/env
import std/num/int64

type step
  Done
  More(perm: list<int64>, counts: list<int64>)

fun range(i: int64, n: int64): div list<int64> {
  if n < i then Nil else Cons(i, range(i + 1.int64, n))
}

fun append_list(l1: list<int64>, l2: list<int64>): total list<int64> {
  match l1
    Nil -> l2
    Cons(x, xs) -> Cons(x, append_list(xs, l2))
}

// Reverse the first h elements of l (acc collects them reversed).
fun rev_prefix(l: list<int64>, h: int64, acc: list<int64>): div list<int64> {
  if h == 0.int64 then
    append_list(acc, l)
  else
    match l
      Nil -> acc
      Cons(x, xs) -> rev_prefix(xs, h - 1.int64, Cons(x, acc))
}

fun count_flips(perm: list<int64>, acc: int64): div int64 {
  match perm
    Nil -> acc
    Cons(h, _) ->
      if h == 1.int64 then
        acc
      else
        count_flips(rev_prefix(perm, h, Nil), acc + 1.int64)
}

fun insert_at(l: list<int64>, j: int64, x: int64): div list<int64> {
  if j == 0.int64 then
    Cons(x, l)
  else
    match l
      Nil -> Cons(x, Nil)
      Cons(y, ys) -> Cons(y, insert_at(ys, j - 1.int64, x))
}

// Rotate the first m elements of perm to the left by one.
fun rotate(perm: list<int64>, m: int64): div list<int64> {
  match perm
    Nil -> Nil
    Cons(x, xs) -> insert_at(xs, m - 1.int64, x)
}

// Counters for the indices i..r-1 are reset to (index + 1), in front of rest.
fun reset_counts(i: int64, r: int64, rest: list<int64>): div list<int64> {
  if i == r then rest else Cons(i + 1.int64, reset_counts(i + 1.int64, r, rest))
}

// Next permutation, as in the reference program; counts holds the counters for indices r..n-1.
fun next_perm(perm: list<int64>, r: int64, counts: list<int64>): div step {
  match counts
    Nil -> Done
    Cons(c, cs) ->
      val p = rotate(perm, r + 1.int64)
      if 1.int64 < c then
        More(p, reset_counts(1.int64, r, Cons(c - 1.int64, cs)))
      else
        next_perm(p, r + 1.int64, cs)
}

fun max_int(a: int64, b: int64): int64 {
  if a < b then b else a
}

fun fannkuch(perm: list<int64>, counts: list<int64>, sign: int64, checksum: int64, maxflips: int64): div int64 {
  val flips = count_flips(perm, 0.int64)
  val cs = checksum + (sign * flips)
  val mf = max_int(maxflips, flips)
  match next_perm(perm, 1.int64, counts)
    Done -> (cs * 100.int64) + mf
    More(p, c) -> fannkuch(p, c, 0.int64 - sign, cs, mf)
}

fun run(n: int64): div int64 {
  fannkuch(range(1.int64, n), range(2.int64, n), 1.int64, 0.int64, 0.int64)
}

fun main_loop(iters: int64, n: int64): <div, console> () {
  val res = run(n)
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, n)
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val n = unjust(parse-int(unjust(head(tail(args))))).int64
  main_loop(iters, n)
}
