module binarytrees

import std/os/env
import std/num/int64

type tree
  Leaf
  Node(left: tree, right: tree)

fun make(d: int64): div tree {
  if d == 0.int64 then
    Node(Leaf, Leaf)
  else
    Node(make(d - 1.int64), make(d - 1.int64))
}

fun check(t: tree): div int64 {
  match t
    Leaf -> 0.int64
    Node(l, r) -> 1.int64 + check(l) + check(r)
}

fun pow2(n: int64): div int64 {
  if n == 0.int64 then 1.int64 else 2.int64 * pow2(n - 1.int64)
}

fun loop_iters(i: int64, d: int64, acc: int64): div int64 {
  if i == 0.int64 then
    acc
  else
    loop_iters(i - 1.int64, d, acc + check(make(d)))
}

fun loop_depths(d: int64, min_depth: int64, max_depth: int64, acc: int64): div int64 {
  if max_depth < d then
    acc
  else
    val iters = pow2(max_depth - d + min_depth)
    loop_depths(d + 2.int64, min_depth, max_depth, acc + loop_iters(iters, d, 0.int64))
}

fun run(n: int64): div int64 {
  val min_depth = 4.int64
  val max_depth = max(min_depth + 2.int64, n)
  val stretch = check(make(max_depth + 1.int64))
  val long_lived = make(max_depth)
  val res = loop_depths(min_depth, min_depth, max_depth, 0.int64)
  stretch + res + check(long_lived)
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
