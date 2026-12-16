module handlersieve

import std/os/env
import std/num/int64

effect prime
  fun prime(e: int64): bool

// Each prime i found installs a new handler that rejects the multiples of i and forwards
// everything else to the enclosing handler.
fun primes(i: int64, n: int64, a: int64): <prime, div> int64 {
  if i > n then
    a
  elif prime(i) then
    with fun prime(e) if e % i == 0.int64 then False else prime(e)
    primes(i + 1.int64, n, a + i)
  else
    primes(i + 1.int64, n, a)
}

fun run(n: int64): div int64 {
  with fun prime(e) True
  primes(2.int64, n, 0.int64)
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
