module coins

import std/os/env
import std/num/int64

fun coins(): list<(int64, int64)> {
  [(250.int64, 55.int64), (100.int64, 88.int64), (25.int64, 88.int64),
   (10.int64, 99.int64), (5.int64, 122.int64), (1.int64, 177.int64)]
}

fun pay(v: int64, cs: list<(int64, int64)>): div int64 {
  if v == 0.int64 then
    1.int64
  else
    match cs
      Nil -> 0.int64
      Cons((c, q), rest) ->
        if v < c then
          pay(v, rest)
        else
          val left =
            if q == 1.int64 then
              pay(v - c, rest)
            else
              pay(v - c, Cons((c, q - 1.int64), rest))
          left + pay(v, rest)
}

fun run(v: int64): div int64 {
  pay(v, coins())
}

fun main_loop(iters: int64, v: int64): <div, console> () {
  val res = run(v)
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, v)
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val v = unjust(parse-int(unjust(head(tail(args))))).int64
  main_loop(iters, v)
}
