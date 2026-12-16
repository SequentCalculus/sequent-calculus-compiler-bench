module knights

import std/os/env
import std/num/int64

type pos
  Pos(x: int64, y: int64)

type scored
  Scored(d: int64, p: pos)

// the knight moves in a fixed order (used to break ties)
fun moves(): list<pos> {
  [Pos(1.int64, 2.int64), Pos(2.int64, 1.int64), Pos(2.int64, -1.int64), Pos(1.int64, -2.int64),
   Pos(-1.int64, -2.int64), Pos(-2.int64, -1.int64), Pos(-2.int64, 1.int64), Pos(-1.int64, 2.int64)]
}

fun member(x: int64, y: int64, l: list<pos>): div bool {
  match l
    Nil -> False
    Cons(Pos(px, py), ps) -> if px == x && py == y then True else member(x, y, ps)
}

fun on_board(n: int64, x: int64, y: int64): bool {
  !(x < 1.int64 || y < 1.int64 || n < x || n < y)
}

// unvisited squares reachable from (x, y), in move order
fun candidates(n: int64, x: int64, y: int64, ms: list<pos>, visited: list<pos>): div list<pos> {
  match ms
    Nil -> Nil
    Cons(Pos(dx, dy), rest) ->
      val qx = x + dx
      val qy = y + dy
      if on_board(n, qx, qy) && !member(qx, qy, visited) then
        Cons(Pos(qx, qy), candidates(n, x, y, rest, visited))
      else
        candidates(n, x, y, rest, visited)
}

fun length_list(l: list<pos>): div int64 {
  match l
    Nil -> 0.int64
    Cons(_, ps) -> 1.int64 + length_list(ps)
}

// number of onward moves from q
fun degree(n: int64, q: pos, visited: list<pos>): div int64 {
  match q
    Pos(x, y) -> length_list(candidates(n, x, y, moves(), visited))
}

// stable insertion by degree
fun insert_scored(s: scored, l: list<scored>): div list<scored> {
  match l
    Nil -> Cons(s, Nil)
    Cons(h, t) ->
      if h.d <= s.d then Cons(h, insert_scored(s, t)) else Cons(s, l)
}

fun sort_loop(n: int64, cs: list<pos>, visited: list<pos>, acc: list<scored>): div list<scored> {
  match cs
    Nil -> acc
    Cons(q, qs) -> sort_loop(n, qs, visited, insert_scored(Scored(degree(n, q, visited), q), acc))
}

// Warnsdorff ordering of the next squares
fun next_moves(n: int64, p: pos, visited: list<pos>): div list<scored> {
  match p
    Pos(x, y) -> sort_loop(n, candidates(n, x, y, moves(), visited), visited, Nil)
}

fun try_moves(n: int64, l: list<scored>, visited: list<pos>, count: int64): div maybe<list<pos>> {
  match l
    Nil -> Nothing
    Cons(Scored(_, q), rest) ->
      match dfs(n, q, Cons(q, visited), count + 1.int64)
        Nothing -> try_moves(n, rest, visited, count)
        Just(t) -> Just(t)
}

// depth-first search with backtracking; visited is the path in reverse order
fun dfs(n: int64, p: pos, visited: list<pos>, count: int64): div maybe<list<pos>> {
  if count == n * n then
    Just(visited)
  else
    try_moves(n, next_moves(n, p, visited), visited, count)
}

fun rev_loop(l: list<pos>, acc: list<pos>): div list<pos> {
  match l
    Nil -> acc
    Cons(p, ps) -> rev_loop(ps, Cons(p, acc))
}

fun checksum(n: int64, l: list<pos>, acc: int64): div int64 {
  match l
    Nil -> acc
    Cons(Pos(x, y), ps) -> checksum(n, ps, ((acc * 31.int64) + ((x * n) + y)) % 1000000007.int64)
}

fun knights(n: int64): div int64 {
  val start = Pos(1.int64, 1.int64)
  match dfs(n, start, Cons(start, Nil), 1.int64)
    Nothing -> 0.int64
    Just(t) -> checksum(n, rev_loop(t, Nil), 0.int64)
}

fun main_loop(iters: int64, n: int64): <div, console> () {
  val res = knights(n)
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
