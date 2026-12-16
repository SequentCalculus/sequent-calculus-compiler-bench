module hofstadter

import std/os/env
import std/num/int64

// Hofstadter Female and Male sequences by naive mutual recursion.
// The result is the sum over i in [0, n] of f(i) + m(i).
fun f(n: int64): div int64 {
  if n == 0.int64 then
    1.int64
  else
    n - m(f(n - 1.int64))
}

fun m(n: int64): div int64 {
  if n == 0.int64 then
    0.int64
  else
    n - f(m(n - 1.int64))
}

fun sum_loop(i: int64, n: int64, acc: int64): div int64 {
  if n < i then
    acc
  else
    sum_loop(i + 1.int64, n, acc + (f(i) + m(i)))
}

fun run(n: int64): div int64 {
  sum_loop(0.int64, n, 0.int64)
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
