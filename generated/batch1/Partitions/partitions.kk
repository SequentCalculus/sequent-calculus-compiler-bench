module partitions

import std/os/env
import std/num/int64

fun partitions(n: int64, k: int64): div int64 {
  if n == 0.int64 then
    1.int64
  elif n < 0.int64 then
    0.int64
  elif k == 0.int64 then
    0.int64
  else
    partitions(n - k, k) + partitions(n, k - 1.int64)
}

fun main_loop(iters: int64, n: int64): <div, console> () {
  val res = partitions(n, n)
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
