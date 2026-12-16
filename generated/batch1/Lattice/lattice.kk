module lattice

import std/os/env
import std/num/int64

type lorder
  Less
  More
  Equal
  Uncomparable

// lattice elements: atoms (the base lattice) or sequences of elements (maps)
type elem
  Atom(a: int64)
  Tup(es: list<elem>)

type epair
  Pair(s: elem, t: elem)

alias cmp = (elem, elem) -> div lorder

type lattice
  Lattice(elems: list<elem>, cmp: cmp)

fun eq_order(o1: lorder, o2: lorder): bool {
  match (o1, o2)
    (Less, Less) -> True
    (More, More) -> True
    (Equal, Equal) -> True
    (Uncomparable, Uncomparable) -> True
    _ -> False
}

fun lex_fixed(base: cmp, fixed: lorder, lhs: list<elem>, rhs: list<elem>): div lorder {
  match (lhs, rhs)
    (Nil, _) -> fixed
    (_, Nil) -> Uncomparable
    (Cons(l, ls), Cons(r, rs)) ->
      val probe = base(l, r)
      if eq_order(probe, Equal) || eq_order(probe, fixed) then
        lex_fixed(base, fixed, ls, rs)
      else
        Uncomparable
}

fun lex_first(base: cmp, lhs: list<elem>, rhs: list<elem>): div lorder {
  match (lhs, rhs)
    (Nil, _) -> Equal
    (_, Nil) -> Uncomparable
    (Cons(l, ls), Cons(r, rs)) ->
      match base(l, r)
        Less -> lex_fixed(base, Less, ls, rs)
        More -> lex_fixed(base, More, ls, rs)
        Equal -> lex_first(base, ls, rs)
        Uncomparable -> Uncomparable
}

// comparison of sequences, given a comparison of their components
fun lexico(base: cmp): cmp {
  fn(lhs, rhs)
    match (lhs, rhs)
      (Tup(ls), Tup(rs)) -> lex_first(base, ls, rs)
      _ -> Uncomparable
}

fun rev_loop(l: list<elem>, acc: list<elem>): list<elem> {
  match l
    Nil -> acc
    Cons(x, xs) -> rev_loop(xs, Cons(x, acc))
}

fun zulu_select_a(test: elem -> div bool, ac: list<elem>, lst: list<elem>): div list<elem> {
  match lst
    Nil -> rev_loop(ac, Nil)
    Cons(head, tail) ->
      if test(head) then zulu_select_a(test, Cons(head, ac), tail)
      else zulu_select_a(test, ac, tail)
}

// select the elements of a list which pass a test
fun zulu_select(test: elem -> div bool, lst: list<elem>): div list<elem> {
  zulu_select_a(test, Nil, lst)
}

fun select_map_a(test: epair -> div bool, ac: list<elem>, lst: list<epair>): div list<elem> {
  match lst
    Nil -> rev_loop(ac, Nil)
    Cons(head, tail) ->
      if test(head) then select_map_a(test, Cons(head.t, ac), tail)
      else select_map_a(test, ac, tail)
}

// select the pairs of a list which pass a test and take their second components
fun select_map(test: epair -> div bool, lst: list<epair>): div list<elem> {
  select_map_a(test, Nil, lst)
}

fun map_and(func: elem -> div bool, lst: list<elem>): div bool {
  match lst
    Nil -> True
    Cons(x, xs) -> if func(x) then map_and(func, xs) else False
}

// the images allowed for new, given the partial map pas
fun maps_1(source: lattice, target: lattice, pas: list<epair>, new_elem: elem): div list<elem> {
  val scmp = source.cmp
  val tcmp = target.cmp
  val less = select_map(fn(p) eq_order(scmp(p.s, new_elem), Less), pas)
  val more = select_map(fn(p) eq_order(scmp(p.s, new_elem), More), pas)
  zulu_select(fn(t) {
      map_and(fn(t2) {
        match tcmp(t2, t)
          Less -> True
          Equal -> True
          _ -> False
      }, less) && map_and(fn(t2) {
        match tcmp(t2, t)
          More -> True
          Equal -> True
          _ -> False
      }, more)
    }, target.elems)
}

fun snds(pas: list<epair>): div list<elem> {
  match pas
    Nil -> Nil
    Cons(Pair(_, t), ps) -> Cons(t, snds(ps))
}

fun append_elems(l1: list<elem>, l2: list<elem>): div list<elem> {
  match l1
    Nil -> l2
    Cons(x, xs) -> Cons(x, append_elems(xs, l2))
}

fun concat_elems(ls: list<list<elem>>): div list<elem> {
  match ls
    Nil -> Nil
    Cons(l, rest) -> append_elems(l, concat_elems(rest))
}

// maps-rest with to-1 = (list (map cdr pas)) and to-collect = (apply append)
fun maps_rest(source: lattice, target: lattice, pas: list<epair>, rest: list<elem>): div list<elem> {
  match rest
    Nil -> Cons(Tup(snds(pas)), Nil)
    Cons(next, rest1) ->
      concat_elems(maps_rest_map(source, target, pas, next, rest1, maps_1(source, target, pas, next)))
}

fun maps_rest_map(source: lattice, target: lattice, pas: list<epair>, next: elem, rest: list<elem>, xs: list<elem>): div list<list<elem>> {
  match xs
    Nil -> Nil
    Cons(x, xs1) ->
      Cons(maps_rest(source, target, Cons(Pair(next, x), pas), rest),
        maps_rest_map(source, target, pas, next, rest, xs1))
}

// the lattice of monotone maps from source to target
fun maps(source: lattice, target: lattice): div lattice {
  Lattice(maps_rest(source, target, Nil, source.elems), lexico(target.cmp))
}

fun sum_list(l: list<int64>): div int64 {
  match l
    Nil -> 0.int64
    Cons(x, xs) -> x + sum_list(xs)
}

// maps-rest with to-1 = 1 and to-collect = sum
fun count_rest(source: lattice, target: lattice, pas: list<epair>, rest: list<elem>): div int64 {
  match rest
    Nil -> 1.int64
    Cons(next, rest1) ->
      sum_list(count_rest_map(source, target, pas, next, rest1, maps_1(source, target, pas, next)))
}

fun count_rest_map(source: lattice, target: lattice, pas: list<epair>, next: elem, rest: list<elem>, xs: list<elem>): div list<int64> {
  match xs
    Nil -> Nil
    Cons(x, xs1) ->
      Cons(count_rest(source, target, Cons(Pair(next, x), pas), rest),
        count_rest_map(source, target, pas, next, rest, xs1))
}

// the number of monotone maps from source to target
fun count_maps(source: lattice, target: lattice): div int64 {
  count_rest(source, target, Nil, source.elems)
}

fun atoms(i: int64, k: int64): div list<elem> {
  if i == k then Nil else Cons(Atom(i), atoms(i + 1.int64, k))
}

// the k-element chain 0 < 1 < ... < k - 1 (the original uses k = 2: low < high)
fun chain(k: int64): div lattice {
  Lattice(atoms(0.int64, k), fn(lhs, rhs)
    match (lhs, rhs)
      (Atom(a), Atom(b)) ->
        if a == b then Equal
        elif a < b then Less
        else More
      _ -> Uncomparable
  )
}

fun run(k: int64): div int64 {
  val l2 = chain(k)
  val l3 = maps(l2, l2)
  val l4 = maps(l3, l3)
  count_maps(l2, l2) + count_maps(l3, l3) + count_maps(l2, l3) + count_maps(l3, l2) + count_maps(l4, l4)
}

fun main_loop(iters: int64, k: int64): <div, console> () {
  val res = run(k)
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, k)
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val k = unjust(parse-int(unjust(head(tail(args))))).int64
  main_loop(iters, k)
}
