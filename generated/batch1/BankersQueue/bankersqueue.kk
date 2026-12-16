module bankersqueue

import std/os/env
import std/num/int64

// Okasaki's banker's queue (strict version): front list, rear list and their lengths,
// with the invariant |rear| <= |front|.
type queue
  Queue(lenf: int64, front: list<int64>, lenr: int64, rear: list<int64>)

type pop
  Pop(x: int64, q: queue)

fun rev_loop(l: list<int64>, acc: list<int64>): total list<int64> {
  match l
    Nil -> acc
    Cons(x, xs) -> rev_loop(xs, Cons(x, acc))
}

fun append_list(l1: list<int64>, l2: list<int64>): total list<int64> {
  match l1
    Nil -> l2
    Cons(x, xs) -> Cons(x, append_list(xs, l2))
}

fun empty(): queue {
  Queue(0.int64, Nil, 0.int64, Nil)
}

fun check(lenf: int64, f: list<int64>, lenr: int64, r: list<int64>): queue {
  if lenr <= lenf then
    Queue(lenf, f, lenr, r)
  else
    Queue(lenf + lenr, append_list(f, rev_loop(r, Nil)), 0.int64, Nil)
}

fun push(q: queue, x: int64): queue {
  match q
    Queue(lenf, f, lenr, r) -> check(lenf, f, lenr + 1.int64, Cons(x, r))
}

fun pop(q: queue): pop {
  match q
    Queue(lenf, f, lenr, r) ->
      match f
        Nil -> Pop(-1.int64, q)
        Cons(x, xs) -> Pop(x, check(lenf - 1.int64, xs, lenr, r))
}

fun length(q: queue): int64 {
  match q
    Queue(lenf, _, _, _) -> lenf
}

fun drain(q: queue, sum: int64): div int64 {
  if length(q) == 0.int64 then
    sum
  else
    match pop(q)
      Pop(x, q2) -> drain(q2, ((sum * 31.int64) + x) % 1000000007.int64)
}

fun loop(i: int64, n: int64, q: queue, sum: int64): div int64 {
  if n < i then
    drain(q, sum)
  else
    match pop(push(push(q, i), i + 1.int64))
      Pop(x, q2) -> loop(i + 1.int64, n, q2, ((sum * 31.int64) + x) % 1000000007.int64)
}

fun run(n: int64): div int64 {
  loop(1.int64, n, empty(), 0.int64)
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
