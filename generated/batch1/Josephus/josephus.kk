module josephus

import std/os/env
import std/num/int64

// Functional queue: front list and reversed rear list.
type queue
  Queue(front: list<int64>, rear: list<int64>)

type pop
  Pop(x: int64, q: queue)

fun rev_loop(l: list<int64>, acc: list<int64>): total list<int64> {
  match l
    Nil -> acc
    Cons(x, xs) -> rev_loop(xs, Cons(x, acc))
}

fun push(q: queue, x: int64): queue {
  match q
    Queue(f, r) -> Queue(f, Cons(x, r))
}

fun pop(q: queue): pop {
  match q
    Queue(f, r) ->
      match f
        Nil ->
          match rev_loop(r, Nil)
            Nil -> Pop(-1.int64, q)
            Cons(x, xs) -> Pop(x, Queue(xs, Nil))
        Cons(x, xs) -> Pop(x, Queue(xs, r))
}

fun range(i: int64, n: int64): div list<int64> {
  if n < i then Nil else Cons(i, range(i + 1.int64, n))
}

// Move the first i people to the back of the queue.
fun rotate(q: queue, i: int64): div queue {
  if i == 0.int64 then
    q
  else
    match pop(q)
      Pop(x, q2) -> rotate(push(q2, x), i - 1.int64)
}

// Eliminate every k-th person from a queue of `size` people; returns the survivor.
fun survivor(q: queue, size: int64, k: int64): div int64 {
  if size == 1.int64 then
    match pop(q)
      Pop(x, _) -> x
  else
    match pop(rotate(q, k - 1.int64))
      Pop(_, q2) -> survivor(q2, size - 1.int64, k)
}

// Sum of the survivors for k = 2..kmax.
fun sum_survivors(n: int64, k: int64, kmax: int64, acc: int64): div int64 {
  if kmax < k then
    acc
  else
    sum_survivors(n, k + 1.int64, kmax, acc + survivor(Queue(range(1.int64, n), Nil), n, k))
}

fun run(n: int64, kmax: int64): div int64 {
  sum_survivors(n, 2.int64, kmax, 0.int64)
}

fun main_loop(iters: int64, n: int64, kmax: int64): <div, console> () {
  val res = run(n, kmax)
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, n, kmax)
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val n = unjust(parse-int(unjust(head(tail(args))))).int64
  val kmax = unjust(parse-int(unjust(head(tail(tail(args)))))).int64
  main_loop(iters, n, kmax)
}
