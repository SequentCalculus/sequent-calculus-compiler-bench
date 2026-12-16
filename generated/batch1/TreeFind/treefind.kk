module treefind

import std/os/env
import std/num/int64

effect found
  ctl found(r: int64): int64

type tree
  Leaf
  Node(left: tree, v: int64, right: tree)

fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

// Complete binary tree of depth d; the node with seed s holds the value
// (s / 65536) % 10000 and its children get the seeds lcg(s) and lcg(s + 1).
fun make(d: int64, s: int64): div tree {
  if d == 0.int64 then
    Leaf
  else
    Node(make(d - 1.int64, lcg(s)), (s / 65536.int64) % 10000.int64, make(d - 1.int64, lcg(s + 1.int64)))
}

// Depth-first search that performs found with value + depth at the first node
// holding the target; returns 0 if the target is not in the tree.
fun find(t: tree, target: int64, depth: int64): <found, div> int64 {
  match t
    Leaf -> 0.int64
    Node(l, v, r) ->
      if v == target then
        found(v + depth)
      else
        find(l, target, depth + 1.int64) + find(r, target, depth + 1.int64)
}

fun search(t: tree, target: int64): div int64 {
  with ctl found(r) r
  find(t, target, 0.int64)
}

fun loop(q: int64, t: tree, s: int64, acc: int64): div int64 {
  if q == 0.int64 then
    acc
  else
    val s1 = lcg(s)
    loop(q - 1.int64, t, s1, acc + search(t, s1 % 1000.int64))
}

fun run(d: int64, m: int64): div int64 {
  val t = make(d, lcg(42.int64))
  loop(m, t, 42.int64, 0.int64)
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
