module splayheap

import std/os/env
import std/num/int64

// Splay heap (Okasaki, Purely Functional Data Structures, Section 5.4)

type heap
  E
  T(left: heap, elem: int64, right: heap)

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

fun partition(pivot: int64, t: heap): div (heap, heap) {
  match t
    E -> (E, E)
    T(a, x, b) ->
      if x <= pivot then
        match b
          E -> (t, E)
          T(b1, y, b2) ->
            if y <= pivot then
              val (small, big) = partition(pivot, b2)
              (T(T(a, x, b1), y, small), big)
            else
              val (small, big) = partition(pivot, b1)
              (T(a, x, small), T(big, y, b2))
      else
        match a
          E -> (E, t)
          T(a1, y, a2) ->
            if y <= pivot then
              val (small, big) = partition(pivot, a2)
              (T(a1, y, small), T(big, x, b))
            else
              val (small, big) = partition(pivot, a1)
              (small, T(big, y, T(a2, x, b)))
}

fun insert(x: int64, t: heap): div heap {
  val (a, b) = partition(x, t)
  T(a, x, b)
}

fun find-min(t: heap): div int64 {
  match t
    E -> -1.int64
    T(E, x, _) -> x
    T(a, _, _) -> find-min(a)
}

fun delete-min(t: heap): div heap {
  match t
    E -> E
    T(E, _, c) -> c
    T(T(E, _, b), y, c) -> T(b, y, c)
    T(T(a, x, b), y, c) -> T(delete-min(a), x, T(b, y, c))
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
