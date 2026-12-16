module floydwarshall

import std/os/env
import std/num/int64

// All-pairs shortest paths on an n-node graph stored as a list of rows.
// The pairs (i, j) in row-major order consume the successive LCG states
// x_1, x_2, ... (x_0 = 42); with r = x / 65536 the weight of (i, j) is
//   0 if i == j, else ((r / 10) % 100) + 1 if r % 10 < 3, else INF (no edge).
// Step k rebuilds the whole matrix as d[i][j] = min(d[i][j], d[i][k] + d[k][j]).
// The result is the sum of all finite distances modulo 1000000007.
val inf = 1000000000.int64

fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

fun skip(k: int64, x: int64): div int64 {
  if k == 0.int64 then x else skip(k - 1.int64, lcg(x))
}

fun weight(i: int64, j: int64, r: int64): int64 {
  if i == j then
    0.int64
  elif r % 10.int64 < 3.int64 then
    ((r / 10.int64) % 100.int64) + 1.int64
  else
    inf
}

fun make_row(i: int64, j: int64, n: int64, x: int64): div list<int64> {
  if j < n then
    val y = lcg(x)
    Cons(weight(i, j, y / 65536.int64), make_row(i, j + 1.int64, n, y))
  else
    Nil
}

fun make_rows(i: int64, n: int64, x: int64): div list<list<int64>> {
  if i < n then
    Cons(make_row(i, 0.int64, n, x), make_rows(i + 1.int64, n, skip(n, x)))
  else
    Nil
}

fun nth(l: list<int64>, k: int64): div int64 {
  match l
    Nil -> -1.int64
    Cons(x, xs) -> if k == 0.int64 then x else nth(xs, k - 1.int64)
}

fun nth_row(m: list<list<int64>>, k: int64): div list<int64> {
  match m
    Nil -> Nil
    Cons(row, rows) -> if k == 0.int64 then row else nth_row(rows, k - 1.int64)
}

// zip row i with row k
fun relax_row(row: list<int64>, dik: int64, rowk: list<int64>): list<int64> {
  match row
    Nil -> Nil
    Cons(dij, rest) ->
      match rowk
        Nil -> Nil
        Cons(dkj, rowk2) -> Cons(min(dij, dik + dkj), relax_row(rest, dik, rowk2))
}

// map over the rows; d[i][k] is column k of row i
fun relax_rows(m: list<list<int64>>, rowk: list<int64>, k: int64): div list<list<int64>> {
  match m
    Nil -> Nil
    Cons(row, rows) -> Cons(relax_row(row, nth(row, k), rowk), relax_rows(rows, rowk, k))
}

fun fw_loop(k: int64, n: int64, m: list<list<int64>>): div list<list<int64>> {
  if k < n then
    fw_loop(k + 1.int64, n, relax_rows(m, nth_row(m, k), k))
  else
    m
}

fun sum_row(row: list<int64>, acc: int64): int64 {
  match row
    Nil -> acc
    Cons(d, rest) ->
      if d < inf then
        sum_row(rest, (acc + d) % 1000000007.int64)
      else
        sum_row(rest, acc)
}

fun sum_rows(m: list<list<int64>>, acc: int64): int64 {
  match m
    Nil -> acc
    Cons(row, rows) -> sum_rows(rows, sum_row(row, acc))
}

fun run(n: int64): div int64 {
  val m = make_rows(0.int64, n, 42.int64)
  sum_rows(fw_loop(0.int64, n, m), 0.int64)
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
