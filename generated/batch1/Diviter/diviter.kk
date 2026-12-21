module diviter

import std/os/env
import std/num/int64

fun create_n(n: int64): div list<()> {
  if n == 0.int64 then
    Nil
  else
    Cons((), create_n(n - 1.int64))
}

fun len<a>(ls: list<a>): total int64 {
  match ls
    Nil -> 0.int64
    Cons(_, xs) -> 1.int64 + len(xs)
}

fun iter_div2(ls: list<()>, acc: list<()>): exn list<()> {
  match ls
    Nil -> acc
    Cons(x, Cons(_, xs)) -> iter_div2(xs, Cons(x, acc))
    _ -> throw("Odd Length List")
}

fun main(): <ndet, exn, div, console, exn> () {
  val args = get-args()
  val n = unjust(parse-int(unjust(head(args)))).int64
  val res = len(iter_div2(create_n(n), Nil))
  println(res)
}
