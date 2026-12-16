module quicksort

import std/os/env
import std/num/int64

fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

fun make_list(n: int64, x: int64): div list<int64> {
  if n == 0.int64 then
    Nil
  else
    val y = lcg(x)
    Cons(y, make_list(n - 1.int64, y))
}

fun partition_list(p: int64, l: list<int64>, lo: list<int64>, hi: list<int64>): div (list<int64>, list<int64>) {
  match l
    Nil -> (lo, hi)
    Cons(x, xs) ->
      if x < p then
        partition_list(p, xs, Cons(x, lo), hi)
      else
        partition_list(p, xs, lo, Cons(x, hi))
}

fun append_list(l1: list<int64>, l2: list<int64>): div list<int64> {
  match l1
    Nil -> l2
    Cons(x, xs) -> Cons(x, append_list(xs, l2))
}

fun quick_sort(l: list<int64>): div list<int64> {
  match l
    Nil -> Nil
    Cons(p, xs) ->
      val (lo, hi) = partition_list(p, xs, Nil, Nil)
      append_list(quick_sort(lo), Cons(p, quick_sort(hi)))
}

fun checksum(l: list<int64>, acc: int64): div int64 {
  match l
    Nil -> acc
    Cons(x, xs) -> checksum(xs, ((acc * 31.int64) + x) % 1000000007.int64)
}

fun run(n: int64): div int64 {
  val l = make_list(n, 42.int64)
  checksum(quick_sort(l), 0.int64)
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
