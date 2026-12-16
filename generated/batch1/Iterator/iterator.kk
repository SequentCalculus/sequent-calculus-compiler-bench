module iterator

import std/os/env
import std/num/int64

effect emit
  fun emit(x: int64): ()

fun range(l: int64, u: int64): <emit, div> () {
  if l > u then
    ()
  else
    emit(l)
    range(l + 1.int64, u)
}

fun run(n: int64): div int64 {
  var s := 0.int64
  with fun emit(x) s := s + x
  range(0.int64, n)
  s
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
