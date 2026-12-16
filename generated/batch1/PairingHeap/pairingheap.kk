module pairingheap

import std/os/env
import std/num/int64

// Pairing heap (Okasaki, Purely Functional Data Structures, Section 5.5)

type heap
  E
  T(elem: int64, subs: list<heap>)

fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

fun make_list(n: int64, x: int64): div list<int64> {
  if n == 0.int64 then
    Nil
  else
    val y = lcg(x)
    Cons(y, make_list(n - 1.int64, y))
}

fun find-min(h: heap): int64 {
  match h
    E -> -1.int64
    T(x, _) -> x
}

fun merge(h1: heap, h2: heap): heap {
  match h1
    E -> h2
    T(x, hs1) ->
      match h2
        E -> h1
        T(y, hs2) ->
          if x <= y then
            T(x, Cons(h2, hs1))
          else
            T(y, Cons(h1, hs2))
}

fun insert(x: int64, h: heap): heap {
  merge(T(x, Nil), h)
}

fun merge-pairs(hs: list<heap>): div heap {
  match hs
    Nil -> E
    Cons(h, Nil) -> h
    Cons(h1, Cons(h2, hs2)) -> merge(merge(h1, h2), merge-pairs(hs2))
}

fun delete-min(h: heap): div heap {
  match h
    E -> E
    T(_, hs) -> merge-pairs(hs)
}

fun build(l: list<int64>, h: heap): div heap {
  match l
    Nil -> h
    Cons(x, xs) -> build(xs, insert(x, h))
}

// repeatedly remove the minimum, producing the sorted list
fun drain(h: heap): div list<int64> {
  match h
    E -> Nil
    T -> Cons(find-min(h), drain(delete-min(h)))
}

fun heap_sort(l: list<int64>): div list<int64> {
  drain(build(l, E))
}

fun checksum(l: list<int64>, acc: int64): div int64 {
  match l
    Nil -> acc
    Cons(x, xs) -> checksum(xs, ((acc * 31.int64) + x) % 1000000007.int64)
}

fun run(n: int64): div int64 {
  val l = make_list(n, 42.int64)
  checksum(heap_sort(l), 0.int64)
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
