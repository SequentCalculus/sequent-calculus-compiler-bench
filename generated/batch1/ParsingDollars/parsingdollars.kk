module parsingdollars

import std/os/env
import std/num/int64

effect read
  fun read(): int64

effect emit
  fun emit(e: int64): ()

effect stop
  ctl stop(): a

fun dollar(): int64 {
  36.int64
}

fun newline(): int64 {
  10.int64
}

fun parse(a: int64): <read, emit, stop, div> () {
  val c = read()
  if c == dollar() then
    parse(a + 1.int64)
  elif c == newline() then
    emit(a)
    parse(0.int64)
  else
    stop()
}

fun sum_emit(action: () -> <emit, div> ()): div int64 {
  var s := 0.int64
  with fun emit(e) s := s + e
  action()
  s
}

fun catch_stop(action: () -> <stop, emit, div> ()): <emit, div> () {
  with ctl stop() ()
  action()
}

// The input: line i (1..n) consists of i dollars followed by a newline.
// The feeder is in line i with j dollars left.
fun feed(n: int64, action: () -> <read, stop, emit, div> ()): <stop, emit, div> () {
  var i := 1.int64
  var j := 1.int64
  with fun read()
    if i > n then
      stop()
    elif j == 0.int64 then
      i := i + 1.int64
      j := i
      newline()
    else
      j := j - 1.int64
      dollar()
  action()
}

fun run(n: int64): div int64 {
  sum_emit { catch_stop { feed(n) { parse(0.int64) } } }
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
