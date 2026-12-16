module triples

import std/os/env
import std/num/int64

effect flip
  ctl flip(): bool

effect fail
  ctl fail(): a

// Nondeterministically choose a number from n down to 1.
fun choice(n: int64): <flip, fail, div> int64 {
  if n < 1.int64 then
    fail()
  elif flip() then
    n
  else
    choice(n - 1.int64)
}

fun hash(i: int64, j: int64, k: int64): int64 {
  ((53.int64 * i) + (2809.int64 * j) + (148877.int64 * k)) % 1000000007.int64
}

fun triple(n: int64, s: int64): <flip, fail, div> int64 {
  val i = choice(n)
  val j = choice(i - 1.int64)
  val k = choice(j - 1.int64)
  if i + j + k == s then
    hash(i, j, k)
  else
    fail()
}

// The results of all successful branches are summed modulo 1000000007.
fun run(n: int64, s: int64): div int64 {
  with handler
    ctl flip()
      val a: int64 = resume(True)
      val b: int64 = resume(False)
      (a + b) % 1000000007.int64
  with handler
    ctl fail() 0.int64
  triple(n, s)
}

fun main_loop(iters: int64, n: int64, s: int64): <div, console> () {
  val res = run(n, s)
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, n, s)
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val n = unjust(parse-int(unjust(head(tail(args))))).int64
  val s = unjust(parse-int(unjust(head(tail(tail(args)))))).int64
  main_loop(iters, n, s)
}
