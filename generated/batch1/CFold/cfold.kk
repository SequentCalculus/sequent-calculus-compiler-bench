module cfold

import std/os/env
import std/num/int64

type expr
  Var(n: int64)
  Val(v: int64)
  Add(e1: expr, e2: expr)
  Mul(e1: expr, e2: expr)

fun mk_expr(n: int64, v: int64): div expr {
  if n == 0.int64 then
    if v == 0.int64 then Var(1.int64) else Val(v)
  else
    Add(mk_expr(n - 1.int64, v + 1.int64), mk_expr(n - 1.int64, max(v - 1.int64, 0.int64)))
}

fun append_add(e0: expr, e3: expr): div expr {
  match e0
    Add(e1, e2) -> Add(e1, append_add(e2, e3))
    _ -> Add(e0, e3)
}

fun append_mul(e0: expr, e3: expr): div expr {
  match e0
    Mul(e1, e2) -> Mul(e1, append_mul(e2, e3))
    _ -> Mul(e0, e3)
}

fun reassoc(e: expr): div expr {
  match e
    Add(e1, e2) -> append_add(reassoc(e1), reassoc(e2))
    Mul(e1, e2) -> append_mul(reassoc(e1), reassoc(e2))
    _ -> e
}

fun cfold(e: expr): div expr {
  match e
    Add(e1, e2) ->
      val e1f = cfold(e1)
      val e2f = cfold(e2)
      match e1f
        Val(a) ->
          match e2f
            Val(b) -> Val(a + b)
            Add(Val(b), f) -> Add(Val(a + b), f)
            Add(f, Val(b)) -> Add(Val(a + b), f)
            _ -> Add(e1f, e2f)
        _ -> Add(e1f, e2f)
    Mul(e1, e2) ->
      val e1f = cfold(e1)
      val e2f = cfold(e2)
      match e1f
        Val(a) ->
          match e2f
            Val(b) -> Val(a * b)
            Mul(Val(b), f) -> Mul(Val(a * b), f)
            Mul(f, Val(b)) -> Mul(Val(a * b), f)
            _ -> Mul(e1f, e2f)
        _ -> Mul(e1f, e2f)
    _ -> e
}

fun eval(e: expr): div int64 {
  match e
    Var(_) -> 0.int64
    Val(v) -> v
    Add(e1, e2) -> eval(e1) + eval(e2)
    Mul(e1, e2) -> eval(e1) * eval(e2)
}

fun run(n: int64): div int64 {
  val e = mk_expr(n, 1.int64)
  eval(cfold(reassoc(e)))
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
