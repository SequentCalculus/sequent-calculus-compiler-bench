module nbe

import std/os/env
import std/num/int64

// Untyped lambda terms with de Bruijn indices.
type term
  Var(i: int64)
  Lam(body: term)
  App(func: term, arg: term)

// Semantic values: functions are represented by meta-level functions, stuck terms by
// neutral values whose variables are de Bruijn levels.
rec type value
  VLam(f: value -> div value)
  VNeutral(n: neutral)

rec type neutral
  NVar(level: int64)
  NApp(n: neutral, v: value)

fun nth(env: list<value>, i: int64): value {
  match env
    Nil -> VNeutral(NVar(-1.int64))
    Cons(v, vs) ->
      if i == 0.int64 then v else nth(vs, i - 1.int64)
}

fun eval(t: term, env: list<value>): div value {
  match t
    Var(i) -> nth(env, i)
    Lam(body) -> VLam(fn(v) eval(body, Cons(v, env)))
    App(f, a) -> do_app(eval(f, env), eval(a, env))
}

fun do_app(f: value, a: value): div value {
  match f
    VLam(g) -> g(a)
    VNeutral(n) -> VNeutral(NApp(n, a))
}

// Read a value back to a term in normal form under `depth` binders.
fun readback(depth: int64, v: value): div term {
  match v
    VLam(g) -> Lam(readback(depth + 1.int64, g(VNeutral(NVar(depth)))))
    VNeutral(n) -> readback_neutral(depth, n)
}

fun readback_neutral(depth: int64, n: neutral): div term {
  match n
    NVar(level) -> Var((depth - level) - 1.int64)
    NApp(n2, v) -> App(readback_neutral(depth, n2), readback(depth, v))
}

fun normalize(t: term): div term {
  readback(0.int64, eval(t, Nil))
}

// f (f (... (f x))) with k applications, where f = Var(1) and x = Var(0).
fun church_body(k: int64): div term {
  if k == 0.int64 then Var(0.int64) else App(Var(1.int64), church_body(k - 1.int64))
}

// The Church numeral \f. \x. f^k x.
fun church(k: int64): div term {
  Lam(Lam(church_body(k)))
}

// add = \m. \n. \f. \x. m f (n f x)
fun add_term(): term {
  Lam(Lam(Lam(Lam(App(App(Var(3.int64), Var(1.int64)), App(App(Var(2.int64), Var(1.int64)), Var(0.int64)))))))
}

// mul = \m. \n. \f. m (n f)
fun mul_term(): term {
  Lam(Lam(Lam(App(Var(2.int64), App(Var(1.int64), Var(0.int64))))))
}

// Number of applications in a term; for a Church numeral in normal form this is its value.
fun count_apps(t: term): div int64 {
  match t
    Var(_) -> 0.int64
    Lam(body) -> count_apps(body)
    App(f, a) -> 1.int64 + count_apps(f) + count_apps(a)
}

// Normalizes add (mul m n) m, which yields the numeral m * n + m.
fun compute(m: int64, n: int64): div int64 {
  val cm = church(m)
  val cn = church(n)
  count_apps(normalize(App(App(add_term(), App(App(mul_term(), cm), cn)), cm)))
}

fun loop(i: int64, n: int64, acc: int64): div int64 {
  if i == 0.int64 then
    acc
  else
    loop(i - 1.int64, n, acc + compute(i, n))
}

fun main_loop(iters: int64, k: int64, n: int64): <div, console> () {
  val res = loop(k, n, 0.int64)
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, k, n)
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val k = unjust(parse-int(unjust(head(tail(args))))).int64
  val n = unjust(parse-int(unjust(head(tail(tail(args)))))).int64
  main_loop(iters, k, n)
}
