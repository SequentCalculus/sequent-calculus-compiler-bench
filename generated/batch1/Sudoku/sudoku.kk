module sudoku

import std/os/env
import std/num/int64

// Richard Bird's Sudoku solver ("Functional Pearl: A program to solve Sudoku", JFP 2006).
// A matrix is a list of rows; the choices matrix holds a list of candidate digits per cell.

// ---- puzzles (81 cells, 0 = blank) ----

fun row(a: int, b: int, c: int, d: int, e: int, f: int, g: int, h: int, i: int, rest: list<int64>): list<int64> {
  Cons(a.int64, Cons(b.int64, Cons(c.int64, Cons(d.int64, Cons(e.int64, Cons(f.int64, Cons(g.int64, Cons(h.int64, Cons(i.int64, rest)))))))))
}

// Example puzzle from the Wikipedia article "Sudoku" (public domain).
fun puzzle1(): list<int64> {
  row(5, 3, 0, 0, 7, 0, 0, 0, 0,
  row(6, 0, 0, 1, 9, 5, 0, 0, 0,
  row(0, 9, 8, 0, 0, 0, 0, 6, 0,
  row(8, 0, 0, 0, 6, 0, 0, 0, 3,
  row(4, 0, 0, 8, 0, 3, 0, 0, 1,
  row(7, 0, 0, 0, 2, 0, 0, 0, 6,
  row(0, 6, 0, 0, 0, 0, 2, 8, 0,
  row(0, 0, 0, 4, 1, 9, 0, 0, 5,
  row(0, 0, 0, 0, 8, 0, 0, 7, 9, Nil)))))))))
}

// Project Euler problem 96, grid 01 (also the first example in Norvig's "Solving Every Sudoku Puzzle").
fun puzzle2(): list<int64> {
  row(0, 0, 3, 0, 2, 0, 6, 0, 0,
  row(9, 0, 0, 3, 0, 5, 0, 0, 1,
  row(0, 0, 1, 8, 0, 6, 4, 0, 0,
  row(0, 0, 8, 1, 0, 2, 9, 0, 0,
  row(7, 0, 0, 0, 0, 0, 0, 0, 8,
  row(0, 0, 6, 7, 0, 8, 2, 0, 0,
  row(0, 0, 2, 6, 0, 9, 5, 0, 0,
  row(8, 0, 0, 2, 0, 3, 0, 0, 9,
  row(0, 0, 5, 0, 1, 0, 3, 0, 0, Nil)))))))))
}

// First puzzle of the "top95" collection (the second example in Norvig's essay).
fun puzzle3(): list<int64> {
  row(4, 0, 0, 0, 0, 0, 8, 0, 5,
  row(0, 3, 0, 0, 0, 0, 0, 0, 0,
  row(0, 0, 0, 7, 0, 0, 0, 0, 0,
  row(0, 2, 0, 0, 0, 0, 0, 6, 0,
  row(0, 0, 0, 0, 8, 0, 4, 0, 0,
  row(0, 0, 0, 0, 1, 0, 0, 0, 0,
  row(0, 0, 0, 6, 0, 3, 0, 7, 0,
  row(5, 0, 0, 2, 0, 0, 0, 0, 0,
  row(1, 0, 4, 0, 0, 0, 0, 0, 0, Nil)))))))))
}

fun puzzles(): list<list<int64>> {
  Cons(puzzle1(), Cons(puzzle2(), Cons(puzzle3(), Nil)))
}

// Renames the digits (d -> ((d + r) % 9) + 1) so that every repetition r solves a different
// but equally hard puzzle.
fun relabel(p: list<int64>, r: int64): div list<int64> {
  match p
    Nil -> Nil
    Cons(d, ds) ->
      if d == 0.int64 then
        Cons(0.int64, relabel(ds, r))
      else
        Cons(((d + r) % 9.int64) + 1.int64, relabel(ds, r))
}

// ---- generic list functions ----

fun take_n(l: list<a>, k: int64): div list<a> {
  if k == 0.int64 then
    Nil
  else
    match l
      Nil -> Nil
      Cons(x, xs) -> Cons(x, take_n(xs, k - 1.int64))
}

fun drop_n(l: list<a>, k: int64): div list<a> {
  if k == 0.int64 then
    l
  else
    match l
      Nil -> Nil
      Cons(_, xs) -> drop_n(xs, k - 1.int64)
}

fun append_list(l1: list<a>, l2: list<a>): div list<a> {
  match l1
    Nil -> l2
    Cons(x, xs) -> Cons(x, append_list(xs, l2))
}

fun concat_all(l: list<list<a>>): div list<a> {
  match l
    Nil -> Nil
    Cons(x, xs) -> append_list(x, concat_all(xs))
}

fun map_concat(l: list<list<list<a>>>): div list<list<a>> {
  match l
    Nil -> Nil
    Cons(x, xs) -> Cons(concat_all(x), map_concat(xs))
}

fun chop(k: int64, l: list<a>): div list<list<a>> {
  match l
    Nil -> Nil
    Cons(_, _) -> Cons(take_n(l, k), chop(k, drop_n(l, k)))
}

fun map_chop(k: int64, l: list<list<a>>): div list<list<list<a>>> {
  match l
    Nil -> Nil
    Cons(x, xs) -> Cons(chop(k, x), map_chop(k, xs))
}

// ---- rows, columns and boxes ----

fun singletons(l: list<a>): div list<list<a>> {
  match l
    Nil -> Nil
    Cons(x, xs) -> Cons(Cons(x, Nil), singletons(xs))
}

fun zip_cons(l: list<a>, m: list<list<a>>): div list<list<a>> {
  match l
    Nil -> Nil
    Cons(x, xs) ->
      match m
        Nil -> Nil
        Cons(r, rs) -> Cons(Cons(x, r), zip_cons(xs, rs))
}

fun cols(m: list<list<a>>): div list<list<a>> {
  match m
    Nil -> Nil
    Cons(xs, Nil) -> singletons(xs)
    Cons(xs, xss) -> zip_cons(xs, cols(xss))
}

fun map_cols(l: list<list<list<a>>>): div list<list<list<a>>> {
  match l
    Nil -> Nil
    Cons(x, xs) -> Cons(cols(x), map_cols(xs))
}

// boxs = unpack . map cols . pack
fun boxs(m: list<list<a>>): div list<list<a>> {
  map_concat(concat_all(map_cols(chop(3.int64, map_chop(3.int64, m)))))
}

// ---- choices and pruning ----

fun digits_from(i: int64): div list<int64> {
  if 9.int64 < i then Nil else Cons(i, digits_from(i + 1.int64))
}

fun choice_row(r: list<int64>): div list<list<int64>> {
  match r
    Nil -> Nil
    Cons(d, ds) ->
      if d == 0.int64 then
        Cons(digits_from(1.int64), choice_row(ds))
      else
        Cons(Cons(d, Nil), choice_row(ds))
}

fun choices(g: list<list<int64>>): div list<list<list<int64>>> {
  match g
    Nil -> Nil
    Cons(r, rs) -> Cons(choice_row(r), choices(rs))
}

// The digits of the fixed (singleton) cells of a row.
fun singles(r: list<list<int64>>): div list<int64> {
  match r
    Nil -> Nil
    Cons(Cons(d, Nil), cs) -> Cons(d, singles(cs))
    Cons(_, cs) -> singles(cs)
}

fun remove_one(y: int64, xs: list<int64>): div list<int64> {
  match xs
    Nil -> Nil
    Cons(x, rest) -> if x == y then rest else Cons(x, remove_one(y, rest))
}

// xs \\ ys
fun diff(xs: list<int64>, ys: list<int64>): div list<int64> {
  match ys
    Nil -> xs
    Cons(y, rest) -> diff(remove_one(y, xs), rest)
}

fun minus(xs: list<int64>, ys: list<int64>): div list<int64> {
  match xs
    Cons(_, Nil) -> xs
    _ -> diff(xs, ys)
}

fun reduce_with(r: list<list<int64>>, s: list<int64>): div list<list<int64>> {
  match r
    Nil -> Nil
    Cons(c, cs) -> Cons(minus(c, s), reduce_with(cs, s))
}

fun reduce_row(r: list<list<int64>>): div list<list<int64>> {
  reduce_with(r, singles(r))
}

fun map_reduce(m: list<list<list<int64>>>): div list<list<list<int64>>> {
  match m
    Nil -> Nil
    Cons(r, rs) -> Cons(reduce_row(r), map_reduce(rs))
}

// prune = pruneBy boxs . pruneBy cols . pruneBy rows, with pruneBy f = f . map reduce . f
fun prune(m: list<list<list<int64>>>): div list<list<list<int64>>> {
  val m1 = map_reduce(m)
  val m2 = cols(map_reduce(cols(m1)))
  boxs(map_reduce(boxs(m2)))
}

// ---- search ----

fun is_member(x: int64, l: list<int64>): div bool {
  match l
    Nil -> False
    Cons(y, ys) -> if x == y then True else is_member(x, ys)
}

fun nodups(l: list<int64>): div bool {
  match l
    Nil -> True
    Cons(x, xs) -> if is_member(x, xs) then False else nodups(xs)
}

fun all_consistent(m: list<list<list<int64>>>): div bool {
  match m
    Nil -> True
    Cons(r, rs) -> if nodups(singles(r)) then all_consistent(rs) else False
}

fun safe(m: list<list<list<int64>>>): div bool {
  if all_consistent(m) then
    if all_consistent(cols(m)) then all_consistent(boxs(m)) else False
  else
    False
}

fun void_row(r: list<list<int64>>): div bool {
  match r
    Nil -> False
    Cons(Nil, _) -> True
    Cons(_, cs) -> void_row(cs)
}

fun is_void(m: list<list<list<int64>>>): div bool {
  match m
    Nil -> False
    Cons(r, rs) -> if void_row(r) then True else is_void(rs)
}

fun blocked(m: list<list<list<int64>>>): div bool {
  if is_void(m) then True elif safe(m) then False else True
}

fun len(l: list<int64>): div int64 {
  match l
    Nil -> 0.int64
    Cons(_, xs) -> 1.int64 + len(xs)
}

fun complete_row(r: list<list<int64>>): div bool {
  match r
    Nil -> True
    Cons(c, cs) -> if len(c) == 1.int64 then complete_row(cs) else False
}

fun complete(m: list<list<list<int64>>>): div bool {
  match m
    Nil -> True
    Cons(r, rs) -> if complete_row(r) then complete(rs) else False
}

// minimum (filter (/= 1) (map length (concat m))), starting from acc
fun min_count_row(r: list<list<int64>>, acc: int64): div int64 {
  match r
    Nil -> acc
    Cons(c, cs) ->
      val n = len(c)
      if n == 1.int64 then
        min_count_row(cs, acc)
      elif n < acc then
        min_count_row(cs, n)
      else
        min_count_row(cs, acc)
}

fun min_count(m: list<list<list<int64>>>, acc: int64): div int64 {
  match m
    Nil -> acc
    Cons(r, rs) -> min_count(rs, min_count_row(r, acc))
}

fun has_best(r: list<list<int64>>, n: int64): div bool {
  match r
    Nil -> False
    Cons(c, cs) -> if len(c) == n then True else has_best(cs, n)
}

fun cons_each(x: a, l: list<list<a>>): div list<list<a>> {
  match l
    Nil -> Nil
    Cons(y, ys) -> Cons(Cons(x, y), cons_each(x, ys))
}

// One row per candidate digit d of the cell: [d] : rest
fun fix_cell(ds: list<int64>, rest: list<list<int64>>): div list<list<list<int64>>> {
  match ds
    Nil -> Nil
    Cons(d, more) -> Cons(Cons(Cons(d, Nil), rest), fix_cell(more, rest))
}

fun expand_row(r: list<list<int64>>, n: int64): div list<list<list<int64>>> {
  match r
    Nil -> Nil
    Cons(c, cs) -> if len(c) == n then fix_cell(c, cs) else cons_each(c, expand_row(cs, n))
}

// One list per element x of l: x : rest
fun with_tail(l: list<a>, rest: list<a>): div list<list<a>> {
  match l
    Nil -> Nil
    Cons(x, xs) -> Cons(Cons(x, rest), with_tail(xs, rest))
}

fun expand_rows(m: list<list<list<int64>>>, n: int64): div list<list<list<list<int64>>>> {
  match m
    Nil -> Nil
    Cons(r, rs) ->
      if has_best(r, n) then
        with_tail(expand_row(r, n), rs)
      else
        cons_each(r, expand_rows(rs, n))
}

// Expand the first cell with the fewest (> 1) choices.
fun expand(m: list<list<list<int64>>>): div list<list<list<list<int64>>>> {
  expand_rows(m, min_count(m, 10.int64))
}

fun collapse_row(r: list<list<int64>>): div list<int64> {
  match r
    Nil -> Nil
    Cons(Nil, cs) -> Cons(0.int64, collapse_row(cs))
    Cons(Cons(d, _), cs) -> Cons(d, collapse_row(cs))
}

fun collapse(m: list<list<list<int64>>>): div list<list<int64>> {
  match m
    Nil -> Nil
    Cons(r, rs) -> Cons(collapse_row(r), collapse(rs))
}

fun search(m: list<list<list<int64>>>): div list<list<list<int64>>> {
  if blocked(m) then
    Nil
  elif complete(m) then
    Cons(collapse(m), Nil)
  else
    search_each(expand(m))
}

fun search_each(ms: list<list<list<list<int64>>>>): div list<list<list<int64>>> {
  match ms
    Nil -> Nil
    Cons(m, rest) -> append_list(search(prune(m)), search_each(rest))
}

fun solve(g: list<list<int64>>): div list<list<list<int64>>> {
  search(prune(choices(g)))
}

// ---- benchmark driver ----

fun checksum_row(r: list<int64>, acc: int64): div int64 {
  match r
    Nil -> acc
    Cons(d, ds) -> checksum_row(ds, ((acc * 31.int64) + d) % 1000000007.int64)
}

fun checksum_grid(g: list<list<int64>>, acc: int64): div int64 {
  match g
    Nil -> acc
    Cons(r, rs) -> checksum_grid(rs, checksum_row(r, acc))
}

fun checksum_grids(gs: list<list<list<int64>>>, acc: int64): div int64 {
  match gs
    Nil -> acc
    Cons(g, rest) -> checksum_grids(rest, checksum_grid(g, acc))
}

fun solve_all(ps: list<list<int64>>, r: int64, acc: int64): div int64 {
  match ps
    Nil -> acc
    Cons(p, rest) -> solve_all(rest, r, checksum_grids(solve(chop(9.int64, relabel(p, r))), acc))
}

fun run_loop(r: int64, n: int64, ps: list<list<int64>>, acc: int64): div int64 {
  if n < r then
    acc
  else
    run_loop(r + 1.int64, n, ps, solve_all(ps, r, acc))
}

fun run(n: int64): div int64 {
  run_loop(1.int64, n, puzzles(), 0.int64)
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
