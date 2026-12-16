module dpll

import std/os/env
import std/num/int64

type clause
  Clause(lits: list<int64>, seed: int64)

type formula
  Formula(clauses: list<list<int64>>, seed: int64)

type res
  Sat(decisions: int64)
  Unsat(decisions: int64)

fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

fun has_var(c: list<int64>, vr: int64): total bool {
  match c
    Nil -> False
    Cons(l, ls) ->
      if l == vr then True
      elif l == (0.int64 - vr) then True
      else has_var(ls, vr)
}

// A clause of k literals over distinct variables 1..v.
fun gen_clause(x: int64, v: int64, k: int64, acc: list<int64>): div clause {
  if k == 0.int64 then
    Clause(acc, x)
  else
    val x1 = lcg(x)
    val vr = ((x1 / 65536.int64) % v) + 1.int64
    if has_var(acc, vr) then
      gen_clause(x1, v, k, acc)
    else
      val x2 = lcg(x1)
      if ((x2 / 65536.int64) % 2.int64) == 0.int64 then
        gen_clause(x2, v, k - 1.int64, Cons(vr, acc))
      else
        gen_clause(x2, v, k - 1.int64, Cons(0.int64 - vr, acc))
}

// A random 3-SAT formula with nc clauses over v variables.
fun gen_formula(x: int64, v: int64, nc: int64, acc: list<list<int64>>): div formula {
  if nc == 0.int64 then
    Formula(acc, x)
  else
    match gen_clause(x, v, 3.int64, Nil)
      Clause(c, x2) -> gen_formula(x2, v, nc - 1.int64, Cons(c, acc))
}

fun contains_lit(c: list<int64>, l: int64): total bool {
  match c
    Nil -> False
    Cons(y, ys) -> if y == l then True else contains_lit(ys, l)
}

fun remove_lit(c: list<int64>, l: int64): total list<int64> {
  match c
    Nil -> Nil
    Cons(y, ys) -> if y == l then remove_lit(ys, l) else Cons(y, remove_lit(ys, l))
}

// Simplify the clause set by setting literal l to true.
fun assign(cs: list<list<int64>>, l: int64): total list<list<int64>> {
  match cs
    Nil -> Nil
    Cons(c, rest) ->
      if contains_lit(c, l) then assign(rest, l)
      else Cons(remove_lit(c, 0.int64 - l), assign(rest, l))
}

fun has_empty(cs: list<list<int64>>): total bool {
  match cs
    Nil -> False
    Cons(Nil, _) -> True
    Cons(_, rest) -> has_empty(rest)
}

// The literal of the first unit clause, or 0 if there is none.
fun find_unit(cs: list<list<int64>>): total int64 {
  match cs
    Nil -> 0.int64
    Cons(Cons(l, Nil), _) -> l
    Cons(_, rest) -> find_unit(rest)
}

// DPLL with unit propagation, splitting on the first literal of the first clause;
// d counts the decisions (splits) made so far.
fun dpll(cs: list<list<int64>>, d: int64): div res {
  match cs
    Nil -> Sat(d)
    Cons(c, _) ->
      if has_empty(cs) then
        Unsat(d)
      else
        val u = find_unit(cs)
        if u == 0.int64 then
          match c
            Nil -> Unsat(d)
            Cons(l, _) ->
              match dpll(assign(cs, l), d + 1.int64)
                Sat(d1) -> Sat(d1)
                Unsat(d1) -> dpll(assign(cs, 0.int64 - l), d1)
        else
          dpll(assign(cs, u), d)
}

// Solve m random instances; returns sat * 1000 + (decisions % 1000).
fun solve_all(i: int64, m: int64, v: int64, nc: int64, x: int64, sat: int64, d: int64): div int64 {
  if i == m then
    (sat * 1000.int64) + (d % 1000.int64)
  else
    match gen_formula(x, v, nc, Nil)
      Formula(cs, x2) ->
        match dpll(cs, d)
          Sat(d1) -> solve_all(i + 1.int64, m, v, nc, x2, sat + 1.int64, d1)
          Unsat(d1) -> solve_all(i + 1.int64, m, v, nc, x2, sat, d1)
}

fun run(m: int64, v: int64): div int64 {
  solve_all(0.int64, m, v, ((426.int64 * v) + 50.int64) / 100.int64, 42.int64, 0.int64, 0.int64)
}

fun main_loop(iters: int64, m: int64, v: int64): <div, console> () {
  val res = run(m, v)
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, m, v)
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val m = unjust(parse-int(unjust(head(tail(args))))).int64
  val v = unjust(parse-int(unjust(head(tail(tail(args)))))).int64
  main_loop(iters, m, v)
}
