module productearly

import std/os/env
import std/num/int64

effect abort
  ctl abort(r: int64): int64

fun enumerate(i: int64): div list<int64> {
  if i < 0.int64 then
    Nil
  else
    Cons(i, enumerate(i - 1.int64))
}

fun product(xs: list<int64>, i: int64): <abort, div> int64 {
  match xs
    Nil -> 0.int64
    Cons(y, ys) ->
      if y == 0.int64 then
        abort(i)
      else
        y * product(ys, i)
}

fun run_product(xs: list<int64>, i: int64): div int64 {
  with ctl abort(r) r
  product(xs, i)
}

fun loop(i: int64, xs: list<int64>, acc: int64): div int64 {
  if i == 0.int64 then
    acc
  else
    loop(i - 1.int64, xs, acc + run_product(xs, i))
}

fun run(n: int64): div int64 {
  val xs = enumerate(1000.int64)
  loop(n, xs, 0.int64)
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
