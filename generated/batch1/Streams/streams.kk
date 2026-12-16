module streams

import std/os/env
import std/num/int64

// Infinite streams; they are not memoized, so every uncons recomputes its result.
type cell
  SCons(hd: int64, tl: () -> div cell)

alias stream = () -> div cell
alias fn-int = int64 -> div int64
alias fn-int2 = (int64, int64) -> div int64
alias pred = int64 -> div bool

fun nats(i: int64): div stream {
  fn() SCons(i, nats(i + 1.int64))
}

fun map_stream(f: fn-int, s: stream): div stream {
  fn()
    match s()
      SCons(x, rest) -> SCons(f(x), map_stream(f, rest))
}

fun filter_cell(p: pred, c: cell): div cell {
  match c
    SCons(x, rest) ->
      if p(x) then
        SCons(x, filter_stream(p, rest))
      else
        filter_cell(p, rest())
}

fun filter_stream(p: pred, s: stream): div stream {
  fn() filter_cell(p, s())
}

fun zip_with(f: fn-int2, s1: stream, s2: stream): div stream {
  fn()
    match s1()
      SCons(x, rest1) ->
        match s2()
          SCons(y, rest2) -> SCons(f(x, y), zip_with(f, rest1, rest2))
}

// Sum of the first n elements of s, modulo 1000000007.
fun sum_take(n: int64, s: stream, acc: int64): div int64 {
  if n == 0.int64 then
    acc
  else
    match s()
      SCons(x, rest) -> sum_take(n - 1.int64, rest, (acc + x) % 1000000007.int64)
}

fun run(n: int64): div int64 {
  val s1 = map_stream(fn(x) (x * x) % 1000.int64, nats(0.int64))
  val s2 = filter_stream(fn(x) x % 3.int64 != 0.int64, nats(0.int64))
  val s3 = zip_with(fn(x, y) x + y, s1, s2)
  sum_take(n, s3, 0.int64)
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
