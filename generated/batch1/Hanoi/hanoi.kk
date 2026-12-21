module hanoi

import std/os/env
import std/num/int64

type move
  Move(from: int64, to: int64)

// Moves for transferring n disks from peg `from` to peg `to`, prepended to `acc`.
fun hanoi(n: int64, from: int64, to: int64, via: int64, acc: list<move>): div list<move> {
  if n == 0.int64 then
    acc
  else
    hanoi(n - 1.int64, from, via, to, Cons(Move(from, to), hanoi(n - 1.int64, via, to, from, acc)))
}

fun len_loop(l: list<move>, acc: int64): total int64 {
  match l
    Nil -> acc
    Cons(_, ms) -> len_loop(ms, acc + 1.int64)
}

fun checksum(l: list<move>, acc: int64): total int64 {
  match l
    Nil -> acc
    Cons(Move(from, to), ms) -> checksum(ms, ((acc * 31.int64) + ((from * 3.int64) + to)) % 1000000007.int64)
}

fun run(n: int64): div int64 {
  val moves = hanoi(n, 1.int64, 3.int64, 2.int64, Nil)
  len_loop(moves, 0.int64) + checksum(moves, 0.int64)
}

fun main(): <exn, console, div, ndet> () {
  val args = get-args()
  val n = unjust(parse-int(unjust(head(args)))).int64
  val res = run(n)
  println(res)
}
