module millerrabin

import std/os/env
import std/num/int64

// Deterministic Miller-Rabin with the bases 2, 3, 5, 7 (correct below 3215031751).
// Counts the primes in [1000000000 - n, 1000000000). All moduli stay below 2^30,
// so every product in powmod and squarings stays below 2^60.
fun powmod(b: int64, e: int64, m: int64): div int64 {
  if e == 0.int64 then
    1.int64
  else
    val h = powmod((b * b) % m, e / 2.int64, m)
    if e % 2.int64 == 1.int64 then (b * h) % m else h
}

fun odd_part(d: int64): div int64 {
  if d % 2.int64 == 0.int64 then odd_part(d / 2.int64) else d
}

fun two_exponent(d: int64): div int64 {
  if d % 2.int64 == 0.int64 then 1.int64 + two_exponent(d / 2.int64) else 0.int64
}

// x != n - 1; square up to s more times looking for n - 1
fun squarings(x: int64, s: int64, n: int64): div bool {
  if s == 0.int64 then
    False
  else
    val y = (x * x) % n
    if y == n - 1.int64 then True else squarings(y, s - 1.int64, n)
}

// n - 1 = d * 2^s with d odd
fun witness_ok(a: int64, d: int64, s: int64, n: int64): div bool {
  val b = a % n
  if b == 0.int64 then
    True
  else
    val x = powmod(b, d, n)
    if x == 1.int64 || x == n - 1.int64 then True else squarings(x, s - 1.int64, n)
}

fun is_prime(n: int64): div bool {
  if n < 2.int64 then
    False
  elif n < 4.int64 then
    True
  elif n % 2.int64 == 0.int64 then
    False
  else
    val d = odd_part(n - 1.int64)
    val s = two_exponent(n - 1.int64)
    witness_ok(2.int64, d, s, n) && witness_ok(3.int64, d, s, n) && witness_ok(5.int64, d, s, n) && witness_ok(7.int64, d, s, n)
}

fun count_loop(i: int64, hi: int64, acc: int64): div int64 {
  if i < hi then
    count_loop(i + 1.int64, hi, if is_prime(i) then acc + 1.int64 else acc)
  else
    acc
}

fun run(n: int64): div int64 {
  val hi = 1000000000.int64
  count_loop(hi - n, hi, 0.int64)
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
