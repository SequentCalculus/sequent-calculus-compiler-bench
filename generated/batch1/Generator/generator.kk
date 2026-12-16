module generator

import std/os/env
import std/num/int64

type tree
  Leaf
  Node(left: tree, value: int64, right: tree)

type generator
  Empty
  Thunk(value: int64, next: () -> div generator)

effect yield
  ctl yield(x: int64): ()

fun make(n: int64): div tree {
  if n == 0.int64 then
    Leaf
  else
    val t = make(n - 1.int64)
    Node(t, n, t)
}

fun iterate(t: tree): <yield, div> () {
  match t
    Leaf -> ()
    Node(l, v, r) ->
      iterate(l)
      yield(v)
      iterate(r)
}

fun generate(f: () -> <yield, div> ()): div generator {
  with handler
    return(x) Empty
    ctl yield(x) Thunk(x, fn() resume(()))
  f()
}

fun sum_gen(a: int64, g: generator): div int64 {
  match g
    Empty -> a
    Thunk(v, f) -> sum_gen(a + v, f())
}

fun run(n: int64): div int64 {
  val t = make(n)
  sum_gen(0.int64, generate(fn() iterate(t)))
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
