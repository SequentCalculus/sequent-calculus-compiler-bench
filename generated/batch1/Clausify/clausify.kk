module clausify

import std/os/env
import std/num/int64

type formula
  Sym(s: int64)
  Not(p: formula)
  Dis(p: formula, q: formula)
  Con(p: formula, q: formula)
  Imp(p: formula, q: formula)
  Eqv(p: formula, q: formula)

type clause
  Clause(pos: list<int64>, neg: list<int64>)

// eliminate connectives other than not, disjunction and conjunction
fun elim(f: formula): div formula {
  match f
    Sym(s) -> Sym(s)
    Not(p) -> Not(elim(p))
    Dis(p, q) -> Dis(elim(p), elim(q))
    Con(p, q) -> Con(elim(p), elim(q))
    Imp(p, q) -> Dis(Not(elim(p)), elim(q))
    Eqv(p, q) -> Con(elim(Imp(p, q)), elim(Imp(q, p)))
}

// shift negation to innermost positions
fun negin(f: formula): div formula {
  match f
    Not(Not(p)) -> negin(p)
    Not(Dis(p, q)) -> Con(negin(Not(p)), negin(Not(q)))
    Not(Con(p, q)) -> Dis(negin(Not(p)), negin(Not(q)))
    Dis(p, q) -> Dis(negin(p), negin(q))
    Con(p, q) -> Con(negin(p), negin(q))
    _ -> f
}

fun conjunct(f: formula): bool {
  match f
    Con(_, _) -> True
    _ -> False
}

// shift disjunction within conjunction
fun disin(f: formula): div formula {
  match f
    Dis(p, Con(q, r)) -> Con(disin(Dis(p, q)), disin(Dis(p, r)))
    Dis(Con(p, q), r) -> Con(disin(Dis(p, r)), disin(Dis(q, r)))
    Dis(p, q) ->
      val dp = disin(p)
      val dq = disin(q)
      if conjunct(dp) || conjunct(dq) then
        disin(Dis(dp, dq))
      else
        Dis(dp, dq)
    Con(p, q) -> Con(disin(p), disin(q))
    _ -> f
}

// split conjunctive proposition into a list of conjuncts
fun split_conj(f: formula, a: list<formula>): div list<formula> {
  match f
    Con(p, q) -> split_conj(p, split_conj(q, a))
    _ -> Cons(f, a)
}

// insertion of an item into an ordered list
fun insert_lit(x: int64, l: list<int64>): div list<int64> {
  match l
    Nil -> Cons(x, Nil)
    Cons(y, ys) ->
      if x < y then
        Cons(x, l)
      elif y < x then
        Cons(y, insert_lit(x, ys))
      else
        l
}

// separate positive and negative literals, eliminating duplicates
fun clause_loop(f: formula, x: clause): div clause {
  match (f, x)
    (Dis(p, q), _) -> clause_loop(p, clause_loop(q, x))
    (Sym(s), Clause(c, a)) -> Clause(insert_lit(s, c), a)
    (Not(Sym(s)), Clause(c, a)) -> Clause(c, insert_lit(s, a))
    _ -> x
}

fun make_clause(f: formula): div clause {
  clause_loop(f, Clause(Nil, Nil))
}

fun elem_lit(x: int64, l: list<int64>): div bool {
  match l
    Nil -> False
    Cons(y, ys) -> if x == y then True else elem_lit(x, ys)
}

fun any_elem(c: list<int64>, a: list<int64>): div bool {
  match c
    Nil -> False
    Cons(x, xs) -> if elem_lit(x, a) then True else any_elem(xs, a)
}

// remove clauses that are tautologies
fun tautclause(cl: clause): div bool {
  match cl
    Clause(c, a) -> any_elem(c, a)
}

// lexicographic comparison of literal lists: -1, 0 or 1
fun compare_list(l1: list<int64>, l2: list<int64>): div int64 {
  match (l1, l2)
    (Nil, Nil) -> 0.int64
    (Nil, _) -> -1.int64
    (_, Nil) -> 1.int64
    (Cons(x, xs), Cons(y, ys)) ->
      if x < y then
        -1.int64
      elif y < x then
        1.int64
      else
        compare_list(xs, ys)
}

fun compare_clause(cl1: clause, cl2: clause): div int64 {
  match (cl1, cl2)
    (Clause(c1, a1), Clause(c2, a2)) ->
      val r = compare_list(c1, c2)
      if r == 0.int64 then compare_list(a1, a2) else r
}

fun insert_clause(x: clause, l: list<clause>): div list<clause> {
  match l
    Nil -> Cons(x, Nil)
    Cons(y, ys) ->
      val r = compare_clause(x, y)
      if r < 0.int64 then
        Cons(x, l)
      elif r > 0.int64 then
        Cons(y, insert_clause(x, ys))
      else
        l
}

// form unique clausal axioms excluding tautologies
fun unicl(a: list<formula>): div list<clause> {
  match a
    Nil -> Nil
    Cons(p, ps) ->
      val x = unicl(ps)
      val cp = make_clause(p)
      if tautclause(cp) then x else insert_clause(cp, x)
}

fun clauses(f: formula): div list<clause> {
  unicl(split_conj(disin(negin(elim(f))), Nil))
}

fun sum_list(l: list<int64>): div int64 {
  match l
    Nil -> 0.int64
    Cons(x, xs) -> x + sum_list(xs)
}

// number of clauses plus the sum of all their literals
fun check(cs: list<clause>): div int64 {
  match cs
    Nil -> 0.int64
    Cons(Clause(c, a), rest) -> 1.int64 + sum_list(c) + sum_list(a) + check(rest)
}

// (a = a = a) as parsed by NoFib's clausify: a = (a = a)
fun eqv3(v: int64): formula {
  Eqv(Sym(v), Eqv(Sym(v), Sym(v)))
}

// (a = a = a) = (a = a = a) = (a = a = a)
fun formula(v: int64): formula {
  Eqv(eqv3(v), Eqv(eqv3(v), eqv3(v)))
}

fun loop(i: int64, acc: int64): div int64 {
  if i == 0.int64 then
    acc
  else
    loop(i - 1.int64, acc + check(clauses(formula(i))))
}

fun main_loop(iters: int64, n: int64): <div, console> () {
  val res = loop(n, 0.int64)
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
