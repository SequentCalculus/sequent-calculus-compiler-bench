module huffman

import std/os/env
import std/num/int64

type htree
  HLeaf(s: int64)
  HNode(l: htree, r: htree)

type pqueue
  PNil
  PCons(w: int64, t: htree, rest: pqueue)

type table
  TNil
  TCons(s: int64, code: list<int64>, rest: table)

fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

// skewed symbol in 0..63: product of two 6-bit fields of the LCG state, scaled down
fun sym_of(x: int64): int64 {
  (((x / 65536.int64) % 64.int64) * ((x / 4194304.int64) % 64.int64)) / 64.int64
}

fun make_syms(n: int64, x: int64): div list<int64> {
  if n == 0.int64 then
    Nil
  else
    val y = lcg(x)
    Cons(sym_of(y), make_syms(n - 1.int64, y))
}

fun zeros(k: int64): div list<int64> {
  if k == 0.int64 then Nil else Cons(0.int64, zeros(k - 1.int64))
}

fun incr_at(l: list<int64>, s: int64): div list<int64> {
  match l
    Nil -> Nil
    Cons(c, cs) ->
      if s == 0.int64 then
        Cons(c + 1.int64, cs)
      else
        Cons(c, incr_at(cs, s - 1.int64))
}

fun count_syms(syms: list<int64>, counts: list<int64>): div list<int64> {
  match syms
    Nil -> counts
    Cons(s, ss) -> count_syms(ss, incr_at(counts, s))
}

fun pq_insert(w: int64, t: htree, q: pqueue): div pqueue {
  match q
    PNil -> PCons(w, t, PNil)
    PCons(w2, t2, rest) ->
      if w2 <= w then
        PCons(w2, t2, pq_insert(w, t, rest))
      else
        PCons(w, t, q)
}

fun init_queue(counts: list<int64>, s: int64, q: pqueue): div pqueue {
  match counts
    Nil -> q
    Cons(c, cs) ->
      if c == 0.int64 then
        init_queue(cs, s + 1.int64, q)
      else
        init_queue(cs, s + 1.int64, pq_insert(c, HLeaf(s), q))
}

fun build_tree(q: pqueue): div htree {
  match q
    PNil -> HLeaf(0.int64)
    PCons(_, t1, PNil) -> t1
    PCons(w1, t1, PCons(w2, t2, rest2)) ->
      build_tree(pq_insert(w1 + w2, HNode(t1, t2), rest2))
}

// a lone leaf (n = 0 or a single distinct symbol) gets a dummy sibling, so every code has >= 1 bit
fun ensure_node(t: htree): htree {
  match t
    HLeaf(s) -> HNode(HLeaf(s), HLeaf((s + 1.int64) % 64.int64))
    HNode(_, _) -> t
}

fun rev_loop(l: list<int64>, acc: list<int64>): div list<int64> {
  match l
    Nil -> acc
    Cons(x, xs) -> rev_loop(xs, Cons(x, acc))
}

fun rev(l: list<int64>): div list<int64> {
  rev_loop(l, Nil)
}

fun make_table(t: htree, path: list<int64>, acc: table): div table {
  match t
    HLeaf(s) -> TCons(s, rev(path), acc)
    HNode(l, r) -> make_table(l, Cons(0.int64, path), make_table(r, Cons(1.int64, path), acc))
}

fun lookup_code(s: int64, tbl: table): div list<int64> {
  match tbl
    TNil -> Nil
    TCons(s2, code, rest) ->
      if s == s2 then
        code
      else
        lookup_code(s, rest)
}

fun append_list(l1: list<int64>, l2: list<int64>): div list<int64> {
  match l1
    Nil -> l2
    Cons(x, xs) -> Cons(x, append_list(xs, l2))
}

// encodes the reversed symbol list back to front, prepending each code
fun encode(syms_rev: list<int64>, tbl: table, acc: list<int64>): div list<int64> {
  match syms_rev
    Nil -> acc
    Cons(s, ss) -> encode(ss, tbl, append_list(lookup_code(s, tbl), acc))
}

fun decode(bits: list<int64>, node: htree, root: htree, acc: list<int64>): div list<int64> {
  match node
    HLeaf(s) -> decode(bits, root, root, Cons(s, acc))
    HNode(l, r) ->
      match bits
        Nil -> rev(acc)
        Cons(b, bs) ->
          if b == 0.int64 then
            decode(bs, l, root, acc)
          else
            decode(bs, r, root, acc)
}

fun list_len(l: list<int64>, acc: int64): div int64 {
  match l
    Nil -> acc
    Cons(_, xs) -> list_len(xs, acc + 1.int64)
}

fun checksum(l: list<int64>, acc: int64): div int64 {
  match l
    Nil -> acc
    Cons(x, xs) -> checksum(xs, ((acc * 31.int64) + x) % 1000000007.int64)
}

fun run(n: int64): div int64 {
  val syms = make_syms(n, 42.int64)
  val counts = count_syms(syms, zeros(64.int64))
  val tree = ensure_node(build_tree(init_queue(counts, 0.int64, PNil)))
  val tbl = make_table(tree, Nil, TNil)
  val bits = encode(rev(syms), tbl, Nil)
  val decoded = decode(bits, tree, tree, Nil)
  (list_len(bits, 0.int64) + checksum(decoded, 0.int64)) % 1000000007.int64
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
