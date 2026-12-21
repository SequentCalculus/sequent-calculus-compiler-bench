module church

import std/os/env
import std/num/int64

alias fn-int = int64 -> div int64
alias church = (fn-int, int64) -> div int64

fun zero(): church {
  fn(f, x) x
}

fun succ(n: church): church {
  fn(f, x) f(n(f, x))
}

fun add(m: church, n: church): church {
  fn(f, x) m(f, n(f, x))
}

fun mul(m: church, n: church): church {
  fn(f, x) m(fn(y) n(f, y), x)
}

fun from_int(i: int64): div church {
  if i == 0.int64 then zero() else succ(from_int(i - 1.int64))
}

fun to_int(n: church): div int64 {
  n(fn(x) x + 1.int64, 0.int64)
}

fun loop(i: int64, acc: int64): div int64 {
  if i == 0.int64 then
    acc
  else
    val c = from_int(i)
    loop(i - 1.int64, acc + to_int(add(mul(c, c), c)))
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val n = unjust(parse-int(unjust(head(args)))).int64
  val res = loop(n, 0.int64)
  println(res)
}
