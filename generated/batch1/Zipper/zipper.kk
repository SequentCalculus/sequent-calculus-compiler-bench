module zipper

import std/os/env
import std/num/int64

type tree
  Leaf
  Node(l: tree, v: int64, r: tree)

type ctx
  Top
  L(c: ctx, v: int64, r: tree)
  R(l: tree, v: int64, c: ctx)

fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

fun make(d: int64): div tree {
  if d == 0.int64 then
    Leaf
  else
    Node(make(d - 1.int64), 0.int64, make(d - 1.int64))
}

fun sum_tree(t: tree): div int64 {
  match t
    Leaf -> 0.int64
    Node(l, v, r) -> sum_tree(l) + v + sum_tree(r)
}

fun incr(t: tree): tree {
  match t
    Leaf -> Leaf
    Node(l, v, r) -> Node(l, v + 1.int64, r)
}

fun zip_up(t: tree, c: ctx): div tree {
  match c
    Top -> t
    L(c1, v, r) -> zip_up(Node(t, v, r), c1)
    R(l, v, c1) -> zip_up(Node(l, v, t), c1)
}

fun go_up(m: int64, x: int64, t: tree, c: ctx, ups: int64): div int64 {
  match c
    Top -> walk(m - 1.int64, x, incr(t), Top, ups)
    L(c1, v, r) -> walk(m - 1.int64, x, incr(Node(t, v, r)), c1, ups + 1.int64)
    R(l, v, c1) -> walk(m - 1.int64, x, incr(Node(l, v, t)), c1, ups + 1.int64)
}

fun walk(m: int64, x: int64, t: tree, c: ctx, ups: int64): div int64 {
  if m == 0.int64 then
    sum_tree(zip_up(t, c)) + ups
  else
    val y = lcg(x)
    val dir = y % 3.int64
    if dir == 0.int64 then
      go_up(m, y, t, c, ups)
    else
      match t
        Leaf -> go_up(m, y, t, c, ups)
        Node(l, v, r) ->
          if dir == 1.int64 then
            walk(m - 1.int64, y, incr(l), L(c, v, r), ups)
          else
            walk(m - 1.int64, y, incr(r), R(l, v, c), ups)
}

fun run(d: int64, m: int64): div int64 {
  walk(m, 42.int64, make(d), Top, 0.int64)
}

fun main_loop(iters: int64, d: int64, m: int64): <div, console> () {
  val res = run(d, m)
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, d, m)
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val d = unjust(parse-int(unjust(head(tail(args))))).int64
  val m = unjust(parse-int(unjust(head(tail(tail(args)))))).int64
  main_loop(iters, d, m)
}
