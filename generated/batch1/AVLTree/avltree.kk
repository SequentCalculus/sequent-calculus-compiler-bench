module avltree

import std/os/env
import std/num/int64

type tree
  Leaf
  Node(left: tree, key: int64, right: tree, height: int64)

fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

fun max-int(a: int64, b: int64): int64 {
  if a >= b then a else b
}

fun tree-height(t: tree): int64 {
  match t
    Leaf -> 0.int64
    Node(_, _, _, h) -> h
}

fun node(l: tree, k: int64, r: tree): tree {
  Node(l, k, r, 1.int64 + max-int(tree-height(l), tree-height(r)))
}

// rebalance a node whose subtrees differ in height by at most 2
fun balance(l: tree, k: int64, r: tree): tree {
  if tree-height(l) > tree-height(r) + 1.int64 then
    match l
      Leaf -> node(l, k, r)
      Node(ll, lk, lr, _) ->
        if tree-height(ll) >= tree-height(lr) then
          node(ll, lk, node(lr, k, r))
        else
          match lr
            Leaf -> node(l, k, r)
            Node(lrl, lrk, lrr, _) -> node(node(ll, lk, lrl), lrk, node(lrr, k, r))
  elif tree-height(r) > tree-height(l) + 1.int64 then
    match r
      Leaf -> node(l, k, r)
      Node(rl, rk, rr, _) ->
        if tree-height(rr) >= tree-height(rl) then
          node(node(l, k, rl), rk, rr)
        else
          match rl
            Leaf -> node(l, k, r)
            Node(rll, rlk, rlr, _) -> node(node(l, k, rll), rlk, node(rlr, rk, rr))
  else
    node(l, k, r)
}

fun insert(x: int64, t: tree): div tree {
  match t
    Leaf -> Node(Leaf, x, Leaf, 1.int64)
    Node(l, k, r, h) ->
      if x < k then balance(insert(x, l), k, r)
      elif x > k then balance(l, k, insert(x, r))
      else Node(l, k, r, h)
}

fun min-key(t: tree): div int64 {
  match t
    Leaf -> -1.int64
    Node(Leaf, k, _, _) -> k
    Node(l, _, _, _) -> min-key(l)
}

fun delete-min(t: tree): div tree {
  match t
    Leaf -> Leaf
    Node(Leaf, _, r, _) -> r
    Node(l, k, r, _) -> balance(delete-min(l), k, r)
}

fun delete(x: int64, t: tree): div tree {
  match t
    Leaf -> Leaf
    Node(l, k, r, _) ->
      if x < k then balance(delete(x, l), k, r)
      elif x > k then balance(l, k, delete(x, r))
      else
        match r
          Leaf -> l
          Node -> balance(l, min-key(r), delete-min(r))
}

fun tree-size(t: tree): div int64 {
  match t
    Leaf -> 0.int64
    Node(l, _, r, _) -> (tree-size(l) + 1.int64) + tree-size(r)
}

// insert the keys of the first n LCG values starting after seed x
fun insert-all(n: int64, x: int64, t: tree): div tree {
  if n == 0.int64 then
    t
  else
    val y = lcg(x)
    insert-all(n - 1.int64, y, insert(y % 1000000.int64, t))
}

// delete the keys of the first n LCG values starting after seed x
fun delete-all(n: int64, x: int64, t: tree): div tree {
  if n == 0.int64 then
    t
  else
    val y = lcg(x)
    delete-all(n - 1.int64, y, delete(y % 1000000.int64, t))
}

fun run(n: int64): div int64 {
  val t = delete-all(n / 2.int64, 42.int64, insert-all(n, 42.int64, Leaf))
  (tree-size(t) * 100.int64) + tree-height(t)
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
