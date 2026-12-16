module statemonad

import std/os/env
import std/num/int64

type pair
  P(value: int64, state: int64)

// A state monad over an int64 state.
alias state = int64 -> div pair
alias kont = int64 -> div state

fun ret_state(v: int64): state {
  fn(s) P(v, s)
}

fun bind_state(m: state, f: kont): state {
  fn(s)
    match m(s)
      P(v, s2) -> f(v)(s2)
}

fun get_state(): state {
  fn(s) P(s, s)
}

fun put_state(x: int64): state {
  fn(s) P(0.int64, x)
}

// for i = 1..n: get s; put ((s * 31) + i) % 1000000007
fun state_loop(i: int64, n: int64): div state {
  if i > n then
    ret_state(0.int64)
  else
    bind_state(get_state(), fn(s) {
      bind_state(put_state(((s * 31.int64) + i) % 1000000007.int64), fn(u) { state_loop(i + 1.int64, n) })
    })
}

fun run_loop(n: int64): div int64 {
  match state_loop(1.int64, n)(0.int64)
    P(v, s) -> s
}

fun main_loop(iters: int64, n: int64): <div, console> () {
  val res = run_loop(n)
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
