module queenscps

import std/os/env
import std/num/int64

// Failure continuation: resumes the search with the number of solutions found so far.
alias failk = int64 -> div int64
// Success continuation: receives a complete placement, the count and the failure
// continuation to backtrack with.
alias succk = (list<int64>, int64, failk) -> div int64

// The queen in row `row` is safe from the queens qs placed in the previous columns,
// the first of which is `dist` columns away.
fun safe(row: int64, dist: int64, qs: list<int64>): bool {
  match qs
    Nil -> True
    Cons(q, rest) ->
      if q == row then
        False
      elif q == row + dist then
        False
      elif q == row - dist then
        False
      else
        safe(row, dist + 1.int64, rest)
}

// Place queens in columns col..n-1.
fun place(col: int64, n: int64, qs: list<int64>, c: int64, sk: succk, fk: failk): div int64 {
  if col == n then
    sk(qs, c, fk)
  else
    try_rows(1.int64, col, n, qs, c, sk, fk)
}

// Try rows row..n for column col; the failure continuation of each attempt tries the next row.
fun try_rows(row: int64, col: int64, n: int64, qs: list<int64>, c: int64, sk: succk, fk: failk): div int64 {
  if n < row then
    fk(c)
  else
    val fk2: failk = fn(c2) try_rows(row + 1.int64, col, n, qs, c2, sk, fk)
    if safe(row, 1.int64, qs) then
      place(col + 1.int64, n, Cons(row, qs), c, sk, fk2)
    else
      fk2(c)
}

// Adds the number of n-queens solutions to c.
fun queens(n: int64, c: int64): div int64 {
  place(0.int64, n, Nil, c, fn(_qs, c2, fk) fk(c2 + 1.int64), fn(c2) c2)
}

fun loop(i: int64, n: int64, acc: int64): div int64 {
  if i == 0.int64 then
    acc
  else
    loop(i - 1.int64, n, queens(n, acc))
}

fun main_loop(iters: int64, n: int64, m: int64): <div, console> () {
  val res = loop(m, n, 0.int64)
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
