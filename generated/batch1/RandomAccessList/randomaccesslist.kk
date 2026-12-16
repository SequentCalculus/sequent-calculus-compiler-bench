module randomaccesslist

import std/os/env
import std/num/int64

type tree
  Leaf(x: int64)
  Node(x: int64, t1: tree, t2: tree)

type rlist
  RNil
  RCons(w: int64, t: tree, rest: rlist)

fun ral_cons(x: int64, ts: rlist): rlist {
  match ts
    RCons(w1, t1, RCons(w2, t2, rest2)) | w1 == w2 ->
      RCons(1.int64 + w1 + w2, Node(x, t1, t2), rest2)
    _ -> RCons(1.int64, Leaf(x), ts)
}

fun tree_lookup(w: int64, i: int64, t: tree): div int64 {
  match t
    Leaf(x) -> if i == 0.int64 then x else 0.int64
    Node(x, t1, t2) ->
      if i == 0.int64 then
        x
      else
        val h = w / 2.int64
        if i <= h then
          tree_lookup(h, i - 1.int64, t1)
        else
          tree_lookup(h, i - 1.int64 - h, t2)
}

fun tree_update(w: int64, i: int64, y: int64, t: tree): div tree {
  match t
    Leaf(_) -> if i == 0.int64 then Leaf(y) else t
    Node(x, t1, t2) ->
      if i == 0.int64 then
        Node(y, t1, t2)
      else
        val h = w / 2.int64
        if i <= h then
          Node(x, tree_update(h, i - 1.int64, y, t1), t2)
        else
          Node(x, t1, tree_update(h, i - 1.int64 - h, y, t2))
}

fun ral_lookup(i: int64, ts: rlist): div int64 {
  match ts
    RNil -> 0.int64
    RCons(w, t, rest) ->
      if i < w then
        tree_lookup(w, i, t)
      else
        ral_lookup(i - w, rest)
}

fun ral_update(i: int64, y: int64, ts: rlist): div rlist {
  match ts
    RNil -> RNil
    RCons(w, t, rest) ->
      if i < w then
        RCons(w, tree_update(w, i, y, t), rest)
      else
        RCons(w, t, ral_update(i - w, y, rest))
}

fun build(i: int64, n: int64, ts: rlist): div rlist {
  if i == n then
    ts
  else
    build(i + 1.int64, n, ral_cons(i, ts))
}

fun update_all(i: int64, n: int64, ts: rlist): div rlist {
  if i == n then
    ts
  else
    val y = ((ral_lookup(i, ts) * 2.int64) + i) % 1000000007.int64
    update_all(i + 1.int64, n, ral_update(i, y, ts))
}

fun sum_all(i: int64, n: int64, ts: rlist, acc: int64): div int64 {
  if i == n then
    acc
  else
    sum_all(i + 1.int64, n, ts, (acc + ral_lookup(i, ts)) % 1000000007.int64)
}

fun run(n: int64): div int64 {
  val ts = build(0.int64, n, RNil)
  val ts2 = update_all(0.int64, n, ts)
  sum_all(0.int64, n, ts2, 0.int64)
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
