module transclos

import std/os/env
import std/num/int64

fun edges(i: int64, n: int64): div list<int64> {
  if i == n then
    Nil
  else
    val rest = edges(i + 1.int64, n)
    val e = (i * n) + (((i * i) + 1.int64) % n)
    if (i % 2.int64) == 0.int64 then
      Cons(e, Cons((i * n) + ((i + 1.int64) % n), rest))
    else
      Cons(e, rest)
}

fun length_list(l: list<int64>): div int64 {
  match l
    Nil -> 0.int64
    Cons(_, xs) -> 1.int64 + length_list(xs)
}

fun take_list(l: list<int64>, k: int64): div list<int64> {
  if k == 0.int64 then
    Nil
  else
    match l
      Nil -> Nil
      Cons(x, xs) -> Cons(x, take_list(xs, k - 1.int64))
}

fun drop_list(l: list<int64>, k: int64): div list<int64> {
  if k == 0.int64 then
    l
  else
    match l
      Nil -> Nil
      Cons(_, xs) -> drop_list(xs, k - 1.int64)
}

fun union_list(xs: list<int64>, ys: list<int64>): div list<int64> {
  match xs
    Nil -> ys
    Cons(x, xs2) ->
      match ys
        Nil -> xs
        Cons(y, ys2) ->
          if x < y then
            Cons(x, union_list(xs2, ys))
          else
            if y < x then
              Cons(y, union_list(xs, ys2))
            else
              Cons(x, union_list(xs2, ys2))
}

fun msort(l: list<int64>, len: int64): div list<int64> {
  if len <= 1.int64 then
    l
  else
    val half = len / 2.int64
    union_list(msort(take_list(l, half), half), msort(drop_list(l, half), len - half))
}

fun succs(a: int64, b: int64, es: list<int64>, n: int64, acc: list<int64>): div list<int64> {
  match es
    Nil -> acc
    Cons(e, es2) ->
      if (e / n) < b then
        succs(a, b, es2, n, acc)
      else
        if (e / n) == b then
          Cons((a * n) + (e % n), succs(a, b, es2, n, acc))
        else
          acc
}

fun compose(rs: list<int64>, es: list<int64>, n: int64): div list<int64> {
  match rs
    Nil -> Nil
    Cons(r, rs2) -> succs(r / n, r % n, es, n, compose(rs2, es, n))
}

fun closure(r: list<int64>, es: list<int64>, n: int64, len: int64): div int64 {
  val c = compose(r, es, n)
  val r2 = union_list(r, msort(c, length_list(c)))
  val len2 = length_list(r2)
  if len2 == len then
    len
  else
    closure(r2, es, n, len2)
}

fun run(n: int64): div int64 {
  val e = edges(0.int64, n)
  val es = msort(e, length_list(e))
  closure(es, es, n, length_list(es))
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
