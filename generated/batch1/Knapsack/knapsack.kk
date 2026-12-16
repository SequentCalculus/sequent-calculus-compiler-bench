module knapsack

import std/os/env
import std/num/int64

type item
  Item(weight: int64, value: int64)

fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

// n items with weights 1..100 and values 1..1000, drawn from the LCG starting at `seed`.
fun make_items(n: int64, seed: int64): div list<item> {
  if n == 0.int64 then
    Nil
  else
    val x1 = lcg(seed)
    val x2 = lcg(x1)
    Cons(Item((x1 % 100.int64) + 1.int64, (x2 % 1000.int64) + 1.int64), make_items(n - 1.int64, x2))
}

fun total_weight(items: list<item>, acc: int64): total int64 {
  match items
    Nil -> acc
    Cons(Item(w, _), rest) -> total_weight(rest, acc + w)
}

fun max_int(a: int64, b: int64): int64 {
  if a < b then b else a
}

// Naive 0/1 knapsack: either skip the first item or (if it fits) take it.
fun best(items: list<item>, cap: int64): total int64 {
  match items
    Nil -> 0.int64
    Cons(Item(w, v), rest) ->
      val skip = best(rest, cap)
      if w <= cap then
        max_int(skip, v + best(rest, cap - w))
      else
        skip
}

fun run(n: int64): div int64 {
  val items = make_items(n, 42.int64)
  best(items, total_weight(items, 0.int64) / 2.int64)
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
