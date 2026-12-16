module unify

import std/os/env
import std/num/int64

// First-order Robinson unification with occurs check, see Unify.sc

type term
  V(x: int64)
  F(f: int64, args: list<term>)

fun num_vars(): int64 {
  6.int64
}

fun lcg(x: int64): int64 {
  ((x * 1103515245.int64) + 12345.int64) % 2147483648.int64
}

fun gen_term(d: int64, off: int64, s: int64): div (term, int64) {
  val s1 = lcg(s)
  val h = s1 / 65536.int64
  if d == 0.int64 || h % 4.int64 == 0.int64 then
    gen_leaf(off, h, s1)
  else
    val (ts, s2) = gen_args(1.int64 + ((h / 4.int64) % 3.int64), d - 1.int64, off, s1)
    (F((h / 12.int64) % 4.int64, ts), s2)
}

fun gen_leaf(off: int64, h: int64, s: int64): (term, int64) {
  if (h / 4.int64) % 2.int64 == 0.int64 then
    (V(off + ((h / 8.int64) % num_vars())), s)
  else
    (F(4.int64 + ((h / 8.int64) % 3.int64), Nil), s)
}

fun gen_args(n: int64, d: int64, off: int64, s: int64): div (list<term>, int64) {
  if n == 0.int64 then
    (Nil, s)
  else
    val (t, s1) = gen_term(d, off, s)
    val (ts, s2) = gen_args(n - 1.int64, d, off, s1)
    (Cons(t, ts), s2)
}

fun gen_subst(v: int64, s: int64): div (list<(int64, term)>, int64) {
  if v == num_vars() then
    (Nil, s)
  else
    val s1 = lcg(s)
    val h = s1 / 65536.int64
    if h % 3.int64 == 0.int64 then
      gen_subst(v + 1.int64, s1)
    else
      val (t, s2) = gen_term(2.int64, num_vars(), s1)
      val (rest, s3) = gen_subst(v + 1.int64, s2)
      (Cons((v, t), rest), s3)
}

fun apply_subst(s: list<(int64, term)>, t: term): div term {
  match t
    V(x) -> lookup_apply(s, x, t)
    F(f, args) -> F(f, apply_list(s, args))
}

fun lookup_apply(s: list<(int64, term)>, x: int64, t: term): div term {
  match s
    Nil -> t
    Cons((y, u), rest) -> if x == y then u else lookup_apply(rest, x, t)
}

fun apply_list(s: list<(int64, term)>, ts: list<term>): div list<term> {
  match ts
    Nil -> Nil
    Cons(t, rest) -> Cons(apply_subst(s, t), apply_list(s, rest))
}

fun walk(s: list<(int64, term)>, t: term): div term {
  match t
    V(x) -> walk_var(s, s, x, t)
    F(_, _) -> t
}

fun walk_var(s: list<(int64, term)>, cur: list<(int64, term)>, x: int64, t: term): div term {
  match cur
    Nil -> t
    Cons((y, u), rest) -> if x == y then walk(s, u) else walk_var(s, rest, x, t)
}

fun occurs(s: list<(int64, term)>, x: int64, t: term): div bool {
  match walk(s, t)
    V(y) -> x == y
    F(_, args) -> occurs_list(s, x, args)
}

fun occurs_list(s: list<(int64, term)>, x: int64, ts: list<term>): div bool {
  match ts
    Nil -> False
    Cons(t, rest) -> if occurs(s, x, t) then True else occurs_list(s, x, rest)
}

fun bind_var(s: list<(int64, term)>, x: int64, t: term): div maybe<list<(int64, term)>> {
  if occurs(s, x, t) then Nothing else Just(Cons((x, t), s))
}

fun unify(s: list<(int64, term)>, a: term, b: term): div maybe<list<(int64, term)>> {
  val wa = walk(s, a)
  val wb = walk(s, b)
  match wa
    V(x) ->
      match wb
        V(y) -> if x == y then Just(s) else Just(Cons((x, wb), s))
        F(_, _) -> bind_var(s, x, wb)
    F(f, ts1) ->
      match wb
        V(y) -> bind_var(s, y, wa)
        F(g, ts2) -> if f == g then unify_list(s, ts1, ts2) else Nothing
}

fun unify_list(s: list<(int64, term)>, ts1: list<term>, ts2: list<term>): div maybe<list<(int64, term)>> {
  match ts1
    Nil ->
      match ts2
        Nil -> Just(s)
        Cons(_, _) -> Nothing
    Cons(a, arest) ->
      match ts2
        Nil -> Nothing
        Cons(b, brest) ->
          match unify(s, a, b)
            Nothing -> Nothing
            Just(s1) -> unify_list(s1, arest, brest)
}

fun resolve(s: list<(int64, term)>, t: term): div term {
  match walk(s, t)
    V(x) -> V(x)
    F(f, args) -> F(f, resolve_list(s, args))
}

fun resolve_list(s: list<(int64, term)>, ts: list<term>): div list<term> {
  match ts
    Nil -> Nil
    Cons(t, rest) -> Cons(resolve(s, t), resolve_list(s, rest))
}

fun term_size(t: term): div int64 {
  match t
    V(_) -> 1.int64
    F(_, args) -> 1.int64 + term_size_list(args)
}

fun term_size_list(ts: list<term>): div int64 {
  match ts
    Nil -> 0.int64
    Cons(t, rest) -> term_size(t) + term_size_list(rest)
}

fun make_pair(k: int64, d: int64, s: int64): div (term, term, int64) {
  val (t1, s1) = gen_term(d, 0.int64, s)
  if k % 4.int64 == 3.int64 then
    val (t2, s2) = gen_term(d, 0.int64, s1)
    (t1, t2, s2)
  else
    val (sigma, s2) = gen_subst(0.int64, s1)
    if k % 4.int64 == 0.int64 then
      (t1, apply_subst(sigma, t1), s2)
    elif k % 4.int64 == 1.int64 then
      (apply_subst(sigma, t1), t1, s2)
    else
      val c = k % num_vars()
      val cyclic = Cons((c, F(0.int64, Cons(V(c), Nil))), sigma)
      (t1, apply_subst(cyclic, t1), s2)
}

fun run_loop(k: int64, m: int64, d: int64, s: int64, succ: int64, total: int64): div int64 {
  if k == m then
    (succ * 1000.int64) + (total % 1000.int64)
  else
    val (a, b, s1) = make_pair(k, d, s)
    match unify(Nil, a, b)
      Nothing -> run_loop(k + 1.int64, m, d, s1, succ, total)
      Just(mgu) -> run_loop(k + 1.int64, m, d, s1, succ + 1.int64, (total + term_size(resolve(mgu, a))) % 1000000007.int64)
}

fun run(m: int64, d: int64): div int64 {
  run_loop(0.int64, m, d, 42.int64, 0.int64, 0.int64)
}

fun main_loop(iters: int64, m: int64, d: int64): <console, div> () {
  val res = run(m, d)
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, m, d)
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val m = unjust(parse-int(unjust(head(tail(args))))).int64
  val d = unjust(parse-int(unjust(head(tail(tail(args)))))).int64
  main_loop(iters, m, d)
}
