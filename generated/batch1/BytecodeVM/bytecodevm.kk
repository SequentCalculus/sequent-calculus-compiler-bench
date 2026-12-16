module bytecodevm

import std/os/env
import std/num/int64

// Stack machine instructions. Binary operations pop b (top) and then a and push
// a OP b; Lt pushes 1 if a < b and 0 otherwise. Jz pops a value and jumps if it is 0.
// Load/Store access local slots; Halt returns the top of the stack.
type instr
  Push(v: int64)
  Add
  Sub
  Mul
  Mod
  Lt
  Jmp(target: int64)
  Jz(target: int64)
  Load(slot: int64)
  Store(slot: int64)
  Dup
  Pop
  Halt

fun head_list<a>(ls: list<a>): exn a {
  match ls {
    Nil -> throw("Empty List")
    Cons(x, _) -> x
  }
}

fun nth_instr(prog: list<instr>, i: int64): div instr {
  match prog
    Nil -> Halt
    Cons(ins, rest) ->
      if i == 0.int64 then ins
      else nth_instr(rest, i - 1.int64)
}

fun nth_slot(locals: list<int64>, i: int64): div int64 {
  match locals
    Nil -> 0.int64
    Cons(x, rest) ->
      if i == 0.int64 then x
      else nth_slot(rest, i - 1.int64)
}

fun set_slot(locals: list<int64>, i: int64, v: int64): div list<int64> {
  match locals
    Nil -> Nil
    Cons(x, rest) ->
      if i == 0.int64 then Cons(v, rest)
      else Cons(x, set_slot(rest, i - 1.int64, v))
}

// Operation codes: 0 = Add, 1 = Sub, 2 = Mul, 3 = Mod, 4 = Lt.
fun arith(op: int64, a: int64, b: int64): int64 {
  if op == 0.int64 then a + b
  elif op == 1.int64 then a - b
  elif op == 2.int64 then a * b
  elif op == 3.int64 then a % b
  elif a < b then 1.int64
  else 0.int64
}

fun binary(op: int64, prog: list<instr>, pc: int64, stack: list<int64>, locals: list<int64>): div int64 {
  match stack
    Cons(b, Cons(a, s2)) -> exec(prog, pc + 1.int64, Cons(arith(op, a, b), s2), locals)
    _ -> -1.int64
}

fun exec(prog: list<instr>, pc: int64, stack: list<int64>, locals: list<int64>): div int64 {
  match nth_instr(prog, pc)
    Push(v) -> exec(prog, pc + 1.int64, Cons(v, stack), locals)
    Add -> binary(0.int64, prog, pc, stack, locals)
    Sub -> binary(1.int64, prog, pc, stack, locals)
    Mul -> binary(2.int64, prog, pc, stack, locals)
    Mod -> binary(3.int64, prog, pc, stack, locals)
    Lt -> binary(4.int64, prog, pc, stack, locals)
    Jmp(target) -> exec(prog, target, stack, locals)
    Jz(target) ->
      match stack
        Nil -> -1.int64
        Cons(v, s1) ->
          if v == 0.int64 then exec(prog, target, s1, locals)
          else exec(prog, pc + 1.int64, s1, locals)
    Load(slot) -> exec(prog, pc + 1.int64, Cons(nth_slot(locals, slot), stack), locals)
    Store(slot) ->
      match stack
        Nil -> -1.int64
        Cons(v, s1) -> exec(prog, pc + 1.int64, s1, set_slot(locals, slot, v))
    Dup ->
      match stack
        Nil -> -1.int64
        Cons(v, s1) -> exec(prog, pc + 1.int64, Cons(v, Cons(v, s1)), locals)
    Pop ->
      match stack
        Nil -> -1.int64
        Cons(_, s1) -> exec(prog, pc + 1.int64, s1, locals)
    Halt ->
      match stack
        Nil -> -1.int64
        Cons(v, _) -> v
}

// Computes acc = (acc * 31 + (i * i - i) % 7) % 1000000007 for i = 0..n-1.
// Slots: 0 = i, 1 = acc, 2 = n.
fun program(n: int64): list<instr> {
  [ // 0: n
    Push(n), Store(2.int64),
    // 2: i = 0
    Push(0.int64), Store(0.int64),
    // 4: acc = 0
    Push(0.int64), Store(1.int64),
    // 6: if not (i < n) goto 29
    Load(0.int64), Load(2.int64), Lt, Jz(29.int64),
    // 10: acc * 31
    Load(1.int64), Push(31.int64), Mul,
    // 13: (i * i - i) % 7
    Load(0.int64), Dup, Mul, Load(0.int64), Sub, Push(7.int64), Mod,
    // 20: acc = (acc * 31 + (i * i - i) % 7) % 1000000007
    Add, Push(1000000007.int64), Mod, Store(1.int64),
    // 24: i = i + 1
    Load(0.int64), Push(1.int64), Add, Store(0.int64),
    // 28: loop
    Jmp(6.int64),
    // 29: return acc
    Load(1.int64), Load(0.int64), Pop, Halt ]
}

fun main_loop(iters: int64, n: int64): <console, div> () {
  val res = exec(program(n), 0.int64, Nil, [0.int64, 0.int64, 0.int64])
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, n)
}

fun main(): <ndet, exn, console, div> () {
  val args = get-args()
  val iters = unjust(parse-int(head_list(args))).int64
  val n = unjust(parse-int(head_list(tail(args)))).int64
  main_loop(iters, n)
}
