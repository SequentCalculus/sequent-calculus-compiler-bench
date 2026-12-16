module exp3

import std/os/env
import std/num/int64

type nat
  Z
  S(n: nat)

fun plus(x: nat, y: nat): div nat {
  match x
    Z -> y
    S(xp) -> S(plus(xp, y))
}

fun mul(x: nat, y: nat): div nat {
  match y
    Z -> Z
    S(yp) -> plus(mul(x, yp), x)
}

fun exp(x: nat, y: nat): div nat {
  match y
    Z -> S(Z)
    S(yp) -> mul(x, exp(x, yp))
}

fun from_int(i: int64): div nat {
  if i < 1.int64 then
    Z
  else
    S(from_int(i - 1.int64))
}

fun to_int(n: nat): div int64 {
  match n
    Z -> 0.int64
    S(m) -> 1.int64 + to_int(m)
}

fun run(n: int64): div int64 {
  to_int(exp(from_int(3.int64), from_int(n)))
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
