module collatz

import std/os/env
import std/num/int64

// Chain length counts the terms including n and the final 1 (so len(1) = 1).
fun chain_length(n: int64): div int64 {
  if n == 1.int64 then
    1.int64
  elif n % 2.int64 == 0.int64 then
    1.int64 + chain_length(n / 2.int64)
  else
    1.int64 + chain_length(3.int64 * n + 1.int64)
}

fun search(i: int64, n: int64, best_start: int64, best_len: int64): div int64 {
  if i < n then
    val len = chain_length(i)
    if best_len < len then
      search(i + 1.int64, n, i, len)
    else
      search(i + 1.int64, n, best_start, best_len)
  else
    best_start * 1000.int64 + best_len
}

fun run(n: int64): div int64 {
  search(1.int64, n, 1.int64, 1.int64)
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
