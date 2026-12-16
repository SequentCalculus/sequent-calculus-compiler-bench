module mccarthy91

import std/os/env
import std/num/int64

// The sum over i in [0, n) of mc91(i % 200): half of the arguments take the
// nested recursion (i % 200 <= 100), the other half return immediately.
fun mc91(n: int64): div int64 {
  if n > 100.int64 then
    n - 10.int64
  else
    mc91(mc91(n + 11.int64))
}

fun sum_loop(i: int64, n: int64, acc: int64): div int64 {
  if i < n then
    sum_loop(i + 1.int64, n, acc + mc91(i % 200.int64))
  else
    acc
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
