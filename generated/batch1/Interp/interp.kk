module interp

import std/os/env
import std/num/int64

// A small lambda calculus with integers; variables are de Bruijn indices.
// Fix(body) is the recursive function `fix self. \x. body`: inside body, Var(0) is the
// argument x and Var(1) is the function itself.
type expr
  Lit(n: int64)
  Var(i: int64)
  Lam(body: expr)
  App(f: expr, a: expr)
  Add(a: expr, b: expr)
  Sub(a: expr, b: expr)
  IfZero(c: expr, t: expr, e: expr)
  Fix(body: expr)

// Values; closures pair a body with its environment, a list of values.
type value
  IntV(n: int64)
  Clo(body: expr, env: list<value>)
  FixClo(body: expr, env: list<value>)

fun nth(env: list<value>, i: int64): value {
  match env
    Nil -> IntV(0.int64)
    Cons(v, vs) ->
      if i == 0.int64 then v else nth(vs, i - 1.int64)
}

fun as_int(v: value): int64 {
  match v
    IntV(n) -> n
    Clo(_, _) -> 0.int64
    FixClo(_, _) -> 0.int64
}

fun eval(e: expr, env: list<value>): div value {
  match e
    Lit(n) -> IntV(n)
    Var(i) -> nth(env, i)
    Lam(body) -> Clo(body, env)
    App(f, a) -> apply(eval(f, env), eval(a, env))
    Add(a, b) -> IntV(as_int(eval(a, env)) + as_int(eval(b, env)))
    Sub(a, b) -> IntV(as_int(eval(a, env)) - as_int(eval(b, env)))
    IfZero(c, t, el) ->
      if as_int(eval(c, env)) == 0.int64 then eval(t, env) else eval(el, env)
    Fix(body) -> FixClo(body, env)
}

fun apply(f: value, v: value): div value {
  match f
    IntV(_) -> IntV(0.int64)
    Clo(body, env) -> eval(body, Cons(v, env))
    FixClo(body, env) -> eval(body, Cons(v, Cons(f, env)))
}

// fix fib. \x. if x == 0 then 0 else if x - 1 == 0 then 1 else fib (x - 1) + fib (x - 2)
fun fib(): expr {
  Fix(
    IfZero(Var(0.int64),
      Lit(0.int64),
      IfZero(Sub(Var(0.int64), Lit(1.int64)),
        Lit(1.int64),
        Add(App(Var(1.int64), Sub(Var(0.int64), Lit(1.int64))),
            App(Var(1.int64), Sub(Var(0.int64), Lit(2.int64)))))))
}

// (\fib. fib n) fib
fun program(n: int64): expr {
  App(Lam(App(Var(0.int64), Lit(n))), fib())
}

fun main_loop(iters: int64, n: int64): <div, console> () {
  val res = as_int(eval(program(n), Nil))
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
