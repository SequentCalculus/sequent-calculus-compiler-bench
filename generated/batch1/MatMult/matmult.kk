module matmult

import std/os/env
import std/num/int64

fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

fun make_row(i: int64, j: int64, n: int64): div list<int64> {
  if j == n then
    Nil
  else
    Cons(lcg((i * n) + j) % 100.int64, make_row(i, j + 1.int64, n))
}

fun make_matrix(i: int64, n: int64): div list<list<int64>> {
  if i == n then
    Nil
  else
    Cons(make_row(i, 0.int64, n), make_matrix(i + 1.int64, n))
}

fun heads(m: list<list<int64>>): div list<int64> {
  match m
    Nil -> Nil
    Cons(row, rows) ->
      match row
        Nil -> heads(rows)
        Cons(x, _) -> Cons(x, heads(rows))
}

fun tails(m: list<list<int64>>): div list<list<int64>> {
  match m
    Nil -> Nil
    Cons(row, rows) ->
      match row
        Nil -> tails(rows)
        Cons(_, xs) -> Cons(xs, tails(rows))
}

fun transpose(m: list<list<int64>>): div list<list<int64>> {
  match m
    Nil -> Nil
    Cons(row, _) ->
      match row
        Nil -> Nil
        Cons(_, _) -> Cons(heads(m), transpose(tails(m)))
}

fun dot(xs: list<int64>, ys: list<int64>, acc: int64): div int64 {
  match xs
    Nil -> acc
    Cons(x, xs2) ->
      match ys
        Nil -> acc
        Cons(y, ys2) -> dot(xs2, ys2, acc + (x * y))
}

fun mult_row(row: list<int64>, cols: list<list<int64>>): div list<int64> {
  match cols
    Nil -> Nil
    Cons(col, cols2) -> Cons(dot(row, col, 0.int64), mult_row(row, cols2))
}

fun mult_rows(rows: list<list<int64>>, cols: list<list<int64>>): div list<list<int64>> {
  match rows
    Nil -> Nil
    Cons(row, rows2) -> Cons(mult_row(row, cols), mult_rows(rows2, cols))
}

fun mult(a: list<list<int64>>, b: list<list<int64>>): div list<list<int64>> {
  mult_rows(a, transpose(b))
}

fun sum_row(row: list<int64>, acc: int64): div int64 {
  match row
    Nil -> acc
    Cons(x, xs) -> sum_row(xs, (acc + x) % 1000000007.int64)
}

fun sum_matrix(m: list<list<int64>>, acc: int64): div int64 {
  match m
    Nil -> acc
    Cons(row, rows) -> sum_matrix(rows, sum_row(row, acc))
}

fun run(n: int64): div int64 {
  val a = make_matrix(0.int64, n)
  sum_matrix(mult(a, a), 0.int64)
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
