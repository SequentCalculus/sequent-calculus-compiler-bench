module sumeuler

import std/os/env
import std/num/int64

fun from_to(m: int64, n: int64): div list<int64> {
  if n < m then
    Nil
  else
    Cons(m, from_to(m + 1.int64, n))
}

fun map_list(f: int64 -> div int64, l: list<int64>): div list<int64> {
  match l
    Nil -> Nil
    Cons(x, xs) -> Cons(f(x), map_list(f, xs))
}

fun filter_list(p: int64 -> div bool, l: list<int64>): div list<int64> {
  match l
    Nil -> Nil
    Cons(x, xs) ->
      if p(x) then
        Cons(x, filter_list(p, xs))
      else
        filter_list(p, xs)
}

fun length_list(l: list<int64>): div int64 {
  match l
    Nil -> 0.int64
    Cons(_, xs) -> 1.int64 + length_list(xs)
}

fun sum_list(l: list<int64>): div int64 {
  match l
    Nil -> 0.int64
    Cons(x, xs) -> x + sum_list(xs)
}

fun hcf(x: int64, y: int64): div int64 {
  if y == 0.int64 then x else hcf(y, x % y)
}

fun relprime(x: int64, y: int64): div bool {
  hcf(x, y) == 1.int64
}

fun euler(n: int64): div int64 {
  length_list(filter_list(fn(y) relprime(n, y), from_to(1.int64, n - 1.int64)))
}

fun sum_euler(n: int64): div int64 {
  sum_list(map_list(fn(k) euler(k), from_to(1.int64, n)))
}

fun run(n: int64): div int64 {
  sum_euler(n)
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
