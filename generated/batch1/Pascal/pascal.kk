module pascal

import std/os/env
import std/num/int64

val modulus = 1000000007.int64

fun append_zero(l: list<int64>): div list<int64> {
  match l
    Nil -> Cons(0.int64, Nil)
    Cons(x, xs) -> Cons(x, append_zero(xs))
}

fun zip_add(xs: list<int64>, ys: list<int64>): div list<int64> {
  match xs
    Nil -> Nil
    Cons(x, xs2) ->
      match ys
        Nil -> Nil
        Cons(y, ys2) -> Cons((x + y) % modulus, zip_add(xs2, ys2))
}

fun next_row(row: list<int64>): div list<int64> {
  zip_add(Cons(0.int64, row), append_zero(row))
}

fun checksum_loop(l: list<int64>, acc: int64): div int64 {
  match l
    Nil -> acc
    Cons(x, xs) -> checksum_loop(xs, ((acc * 31.int64) + x) % modulus)
}

fun checksum(l: list<int64>): div int64 {
  checksum_loop(l, 0.int64)
}

fun rows_loop(i: int64, n: int64, row: list<int64>, acc: int64): div int64 {
  val acc2 = (acc + checksum(row)) % modulus
  if i == n then
    acc2
  else
    rows_loop(i + 1.int64, n, next_row(row), acc2)
}

fun run(n: int64): div int64 {
  rows_loop(0.int64, n, Cons(1.int64, Nil), 0.int64)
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
