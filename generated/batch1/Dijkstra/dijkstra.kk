module dijkstra

import std/os/env
import std/num/int64

// Single-source shortest paths from node 0 with a leftist heap of (dist, node)
// and lazy deletion. The adjacency lists and the distance table are persistent
// binary search trees keyed by node id, both built perfectly balanced over [0, n).
// Graph: node u has m out-edges; the nodes in order 0, 1, ... consume two LCG states
// (seed 42) per edge: x1 gives the target (x1 / 16) % n, x2 the weight ((x2 / 65536) % 100) + 1.
// The result is the sum of the distances of the reachable nodes modulo 1000000007.
type edges
  ENil
  ECons(target: int64, weight: int64, rest: edges)

type adjtree
  ALeaf
  ANode(left: adjtree, key: int64, edges: edges, right: adjtree)

type disttree
  DLeaf
  DNode(left: disttree, key: int64, dist: int64, right: disttree)

type heap
  HLeaf
  HNode(rank: int64, dist: int64, node: int64, left: heap, right: heap)

val inf = 1000000000.int64

fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

fun skip(k: int64, x: int64): div int64 {
  if k == 0.int64 then x else skip(k - 1.int64, lcg(x))
}

fun gen_edges(e: int64, m: int64, n: int64, x: int64): div edges {
  if e < m then
    val x1 = lcg(x)
    val x2 = lcg(x1)
    ECons((x1 / 16.int64) % n, ((x2 / 65536.int64) % 100.int64) + 1.int64, gen_edges(e + 1.int64, m, n, x2))
  else
    ENil
}

// builds the nodes [lo, hi) in order, starting from LCG state x
fun build_adj(lo: int64, hi: int64, m: int64, n: int64, x: int64): div (adjtree, int64) {
  if lo < hi then
    val mid = (lo + hi) / 2.int64
    val (left, x1) = build_adj(lo, mid, m, n, x)
    val es = gen_edges(0.int64, m, n, x1)
    val (right, x2) = build_adj(mid + 1.int64, hi, m, n, skip(2.int64 * m, x1))
    (ANode(left, mid, es, right), x2)
  else
    (ALeaf, x)
}

fun lookup_adj(t: adjtree, k: int64): edges {
  match t
    ALeaf -> ENil
    ANode(left, key, es, right) ->
      if k < key then lookup_adj(left, k)
      elif key < k then lookup_adj(right, k)
      else es
}

fun build_dist(lo: int64, hi: int64): div disttree {
  if lo < hi then
    val mid = (lo + hi) / 2.int64
    DNode(build_dist(lo, mid), mid, inf, build_dist(mid + 1.int64, hi))
  else
    DLeaf
}

fun lookup_dist(t: disttree, k: int64): int64 {
  match t
    DLeaf -> inf
    DNode(left, key, d, right) ->
      if k < key then lookup_dist(left, k)
      elif key < k then lookup_dist(right, k)
      else d
}

fun update_dist(t: disttree, k: int64, v: int64): disttree {
  match t
    DLeaf -> DNode(DLeaf, k, v, DLeaf)
    DNode(left, key, d, right) ->
      if k < key then DNode(update_dist(left, k, v), key, d, right)
      elif key < k then DNode(left, key, d, update_dist(right, k, v))
      else DNode(left, key, v, right)
}

fun sum_dist(t: disttree, acc: int64): int64 {
  match t
    DLeaf -> acc
    DNode(left, _, d, right) ->
      if d < inf then sum_dist(right, (sum_dist(left, acc) + d) % 1000000007.int64)
      else sum_dist(right, sum_dist(left, acc))
}

fun heap_rank(h: heap): int64 {
  match h
    HLeaf -> 0.int64
    HNode(r, _, _, _, _) -> r
}

fun make_node(d: int64, u: int64, a: heap, b: heap): heap {
  if heap_rank(b) <= heap_rank(a) then HNode(heap_rank(b) + 1.int64, d, u, a, b)
  else HNode(heap_rank(a) + 1.int64, d, u, b, a)
}

fun heap_merge(h1: heap, h2: heap): div heap {
  match h1
    HLeaf -> h2
    HNode(_, d1, u1, l1, rest1) ->
      match h2
        HLeaf -> h1
        HNode(_, d2, u2, l2, rest2) ->
          if d1 <= d2 then make_node(d1, u1, l1, heap_merge(rest1, h2))
          else make_node(d2, u2, l2, heap_merge(h1, rest2))
}

fun heap_insert(h: heap, d: int64, u: int64): div heap {
  heap_merge(HNode(1.int64, d, u, HLeaf, HLeaf), h)
}

fun dijkstra(h: heap, dist: disttree, adj: adjtree): div disttree {
  match h
    HLeaf -> dist
    HNode(_, d, u, left, right) ->
      val rest = heap_merge(left, right)
      if lookup_dist(dist, u) < d then dijkstra(rest, dist, adj)
      else relax(lookup_adj(adj, u), d, rest, dist, adj)
}

fun relax(es: edges, d: int64, h: heap, dist: disttree, adj: adjtree): div disttree {
  match es
    ENil -> dijkstra(h, dist, adj)
    ECons(v, w, rest) ->
      val nd = d + w
      if nd < lookup_dist(dist, v) then
        relax(rest, d, heap_insert(h, nd, v), update_dist(dist, v, nd), adj)
      else
        relax(rest, d, h, dist, adj)
}

fun run(n: int64, m: int64): div int64 {
  val (adj, _) = build_adj(0.int64, n, m, n, 42.int64)
  val dist = update_dist(build_dist(0.int64, n), 0.int64, 0.int64)
  sum_dist(dijkstra(heap_insert(HLeaf, 0.int64, 0.int64), dist, adj), 0.int64)
}

fun main_loop(iters: int64, n: int64, m: int64): <div, console> () {
  val res = run(n, m)
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, n, m)
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val n = unjust(parse-int(unjust(head(tail(args))))).int64
  val m = unjust(parse-int(unjust(head(tail(tail(args)))))).int64
  main_loop(iters, n, m)
}
