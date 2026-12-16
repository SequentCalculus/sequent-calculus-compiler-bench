module binomialheap

import std/os/env
import std/num/int64

// Binomial heap (Okasaki, Purely Functional Data Structures, Section 3.2):
// a list of binomial trees in increasing order of rank

type tree
  Node(rank: int64, elem: int64, children: list<tree>)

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

fun rev-trees(l: list<tree>, acc: list<tree>): div list<tree> {
  match l
    Nil -> acc
    Cons(t, ts) -> rev-trees(ts, Cons(t, acc))
}

fun tree-rank(t: tree): int64 {
  match t
    Node(r, _, _) -> r
}

fun tree-root(t: tree): int64 {
  match t
    Node(_, x, _) -> x
}

fun link(t1: tree, t2: tree): tree {
  match t1
    Node(r, x1, c1) ->
      match t2
        Node(_, x2, c2) ->
          if x1 <= x2 then
            Node(r + 1.int64, x1, Cons(t2, c1))
          else
            Node(r + 1.int64, x2, Cons(t1, c2))
}

fun ins-tree(t: tree, ts: list<tree>): div list<tree> {
  match ts
    Nil -> Cons(t, Nil)
    Cons(t2, ts2) ->
      if tree-rank(t) < tree-rank(t2) then
        Cons(t, ts)
      else
        ins-tree(link(t, t2), ts2)
}

fun insert(x: int64, ts: list<tree>): div list<tree> {
  ins-tree(Node(0.int64, x, Nil), ts)
}

fun merge(ts1: list<tree>, ts2: list<tree>): div list<tree> {
  match ts1
    Nil -> ts2
    Cons(t1, ts1r) ->
      match ts2
        Nil -> ts1
        Cons(t2, ts2r) ->
          if tree-rank(t1) < tree-rank(t2) then
            Cons(t1, merge(ts1r, ts2))
          elif tree-rank(t2) < tree-rank(t1) then
            Cons(t2, merge(ts1, ts2r))
          else
            ins-tree(link(t1, t2), merge(ts1r, ts2r))
}

fun remove-min-tree(ts: list<tree>): div (tree, list<tree>) {
  match ts
    Nil -> (Node(0.int64, -1.int64, Nil), Nil)
    Cons(t, Nil) -> (t, Nil)
    Cons(t, rest) ->
      val (t2, ts2) = remove-min-tree(rest)
      if tree-root(t) <= tree-root(t2) then
        (t, rest)
      else
        (t2, Cons(t, ts2))
}

fun find-min(ts: list<tree>): div int64 {
  val (t, _) = remove-min-tree(ts)
  tree-root(t)
}

fun delete-min(ts: list<tree>): div list<tree> {
  match remove-min-tree(ts)
    (Node(_, _, ts1), ts2) -> merge(rev-trees(ts1, Nil), ts2)
}

fun build(l: list<int64>, h: list<tree>): div list<tree> {
  match l
    Nil -> h
    Cons(x, xs) -> build(xs, insert(x, h))
}

// repeatedly remove the minimum, producing the sorted list
fun drain(h: list<tree>): div list<int64> {
  match h
    Nil -> Nil
    Cons -> Cons(find-min(h), drain(delete-min(h)))
}

fun heap_sort(l: list<int64>): div list<int64> {
  drain(build(l, Nil))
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
