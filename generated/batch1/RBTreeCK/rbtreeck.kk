module rbtreeck

import std/os/env
import std/num/int64

type color
  Red
  Black

type tree
  Node(color: color, left: tree, key: int64, value: bool, right: tree)
  Leaf

fun tree/is-red(t: tree): bool {
  match t
    Node(Red) -> True
    _ -> False
}

fun balance-left(l: tree, k: int64, v: bool, r: tree): tree {
  match l
    Node(_, Node(Red, lx, kx, vx, rx), ky, vy, ry)
      -> Node(Red, Node(Black, lx, kx, vx, rx), ky, vy, Node(Black, ry, k, v, r))
    Node(_, ly, ky, vy, Node(Red, lx, kx, vx, rx))
      -> Node(Red, Node(Black, ly, ky, vy, lx), kx, vx, Node(Black, rx, k, v, r))
    Node(_, lx, kx, vx, rx)
      -> Node(Black, Node(Red, lx, kx, vx, rx), k, v, r)
    Leaf -> Leaf
}

fun balance-right(l: tree, k: int64, v: bool, r: tree): tree {
  match r
    Node(_, Node(Red, lx, kx, vx, rx), ky, vy, ry)
      -> Node(Red, Node(Black, l, k, v, lx), kx, vx, Node(Black, rx, ky, vy, ry))
    Node(_, lx, kx, vx, Node(Red, ly, ky, vy, ry))
      -> Node(Red, Node(Black, l, k, v, lx), kx, vx, Node(Black, ly, ky, vy, ry))
    Node(_, lx, kx, vx, rx)
      -> Node(Black, l, k, v, Node(Red, lx, kx, vx, rx))
    Leaf -> Leaf
}

fun ins(t: tree, k: int64, v: bool): div tree {
  match t
    Leaf -> Node(Red, Leaf, k, v, Leaf)
    Node(Red, l, kx, vx, r)
      -> if k < kx then Node(Red, ins(l, k, v), kx, vx, r)
         elif k > kx then Node(Red, l, kx, vx, ins(r, k, v))
         else Node(Red, l, k, v, r)
    Node(Black, l, kx, vx, r)
      -> if k < kx then (if is-red(l) then balance-left(ins(l, k, v), kx, vx, r)
                                      else Node(Black, ins(l, k, v), kx, vx, r))
         elif k > kx then (if is-red(r) then balance-right(l, kx, vx, ins(r, k, v))
                                        else Node(Black, l, kx, vx, ins(r, k, v)))
         else Node(Black, l, k, v, r)
}

fun set-black(t: tree): tree {
  match t
    Node(_, l, k, v, r) -> Node(Black, l, k, v, r)
    _ -> t
}

fun insert(t: tree, k: int64, v: bool): div tree {
  set-black(ins(t, k, v))
}

fun count(t: tree, acc: int64): div int64 {
  match t
    Leaf -> acc
    Node(_, l, _, v, r) ->
      if v then count(r, count(l, acc) + 1.int64) else count(r, count(l, acc))
}

fun make-tree-aux(n: int64, t: tree, acc: list<tree>): div list<tree> {
  if n <= 0.int64 then
    Cons(t, acc)
  else
    val n1 = n - 1.int64
    val t1 = insert(t, n1, n1 % 10.int64 == 0.int64)
    if n1 % 5.int64 == 0.int64 then
      make-tree-aux(n1, t1, Cons(t1, acc))
    else
      make-tree-aux(n1, t1, acc)
}

fun make-tree(n: int64): div list<tree> {
  make-tree-aux(n, Leaf, Nil)
}

fun length-trees(l: list<tree>, acc: int64): div int64 {
  match l
    Nil -> acc
    Cons(_, ts) -> length-trees(ts, acc + 1.int64)
}

fun count-head(l: list<tree>): div int64 {
  match l
    Nil -> 0.int64
    Cons(t, _) -> count(t, 0.int64)
}

fun run(n: int64): div int64 {
  match make-tree(n)
    Nil -> 0.int64
    Cons(t, saved) -> count(t, 0.int64) + (length-trees(saved, 0.int64) + count-head(saved))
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
