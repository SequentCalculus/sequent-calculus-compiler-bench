module treesort

import std/os/env
import std/num/int64

type tree
  Leaf
  Node(left: tree, key: int64, right: tree)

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

fun insert(x: int64, t: tree): div tree {
  match t
    Leaf -> Node(Leaf, x, Leaf)
    Node(l, y, r) ->
      if x < y then
        Node(insert(x, l), y, r)
      else
        Node(l, y, insert(x, r))
}

fun build(l: list<int64>, t: tree): div tree {
  match l
    Nil -> t
    Cons(x, xs) -> build(xs, insert(x, t))
}

fun flatten(t: tree, acc: list<int64>): div list<int64> {
  match t
    Leaf -> acc
    Node(l, y, r) -> flatten(l, Cons(y, flatten(r, acc)))
}

fun tree_sort(l: list<int64>): div list<int64> {
  flatten(build(l, Leaf), Nil)
}

fun checksum(l: list<int64>, acc: int64): div int64 {
  match l
    Nil -> acc
    Cons(x, xs) -> checksum(xs, ((acc * 31.int64) + x) % 1000000007.int64)
}

fun run(n: int64): div int64 {
  val l = make_list(n, 42.int64)
  checksum(tree_sort(l), 0.int64)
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
