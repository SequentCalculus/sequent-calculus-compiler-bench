module fibc

import std/os/env
import std/num/int64

effect ret
  ctl ret(i: int64): int64

fun ret_id(action: () -> <div, ret> int64): div int64 {
  with ctl ret(i) i
  action()
}

fun addc(x: int64, y: int64): <ret, div> int64 {
  if y == 0.int64 then
    ret(x)
  else
    addc(x + 1.int64, y - 1.int64)
}

fun fibc(x: int64): <ret, div> int64 {
  if x == 0.int64 then
    ret(0.int64)
  elif x - 1.int64 == 0.int64 then
    ret(1.int64)
  else
    addc(
      ret_id(fn() fibc(x - 1.int64)),
      ret_id(fn() fibc(x - 2.int64))
    )
}

fun main_loop(iters: int64, n: int64): <console, div> () {
  val res = ret_id(fn() fibc(n))
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, n)
}

fun main(): <ndet, exn, console, div> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val n = unjust(parse-int(unjust(head(tail(args))))).int64
  main_loop(iters, n)
}
