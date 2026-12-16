data List[A] { Nil, Cons(a: A, as: List[A]) }

// Stack machine instructions. Binary operations pop b (top) and then a and push
// a OP b; Lt pushes 1 if a < b and 0 otherwise. Jz pops a value and jumps if it is 0.
// Load/Store access local slots; Halt returns the top of the stack.
data Instr {
  Push(v: i64),
  Add,
  Sub,
  Mul,
  Mod,
  Lt,
  Jmp(target: i64),
  Jz(target: i64),
  Load(slot: i64),
  Store(slot: i64),
  Dup,
  Pop,
  Halt
}

def nth_instr(prog: List[Instr], i: i64): Instr {
  prog.case[Instr] {
    Nil => Halt,
    Cons(ins, rest) =>
      if i == 0 {
        ins
      } else {
        nth_instr(rest, i - 1)
      }
  }
}

def nth_slot(locals: List[i64], i: i64): i64 {
  locals.case[i64] {
    Nil => 0,
    Cons(x, rest) =>
      if i == 0 {
        x
      } else {
        nth_slot(rest, i - 1)
      }
  }
}

def set_slot(locals: List[i64], i: i64, v: i64): List[i64] {
  locals.case[i64] {
    Nil => Nil,
    Cons(x, rest) =>
      if i == 0 {
        Cons(v, rest)
      } else {
        Cons(x, set_slot(rest, i - 1, v))
      }
  }
}

// Operation codes: 0 = Add, 1 = Sub, 2 = Mul, 3 = Mod, 4 = Lt.
def arith(op: i64, a: i64, b: i64): i64 {
  if op == 0 {
    a + b
  } else {
    if op == 1 {
      a - b
    } else {
      if op == 2 {
        a * b
      } else {
        if op == 3 {
          a % b
        } else {
          if a < b {
            1
          } else {
            0
          }
        }
      }
    }
  }
}

def binary(op: i64, prog: List[Instr], pc: i64, stack: List[i64], locals: List[i64]): i64 {
  stack.case[i64] {
    Nil => -1,
    Cons(b, s1) =>
      s1.case[i64] {
        Nil => -1,
        Cons(a, s2) => exec(prog, pc + 1, Cons(arith(op, a, b), s2), locals)
      }
  }
}

def exec(prog: List[Instr], pc: i64, stack: List[i64], locals: List[i64]): i64 {
  nth_instr(prog, pc).case {
    Push(v) => exec(prog, pc + 1, Cons(v, stack), locals),
    Add => binary(0, prog, pc, stack, locals),
    Sub => binary(1, prog, pc, stack, locals),
    Mul => binary(2, prog, pc, stack, locals),
    Mod => binary(3, prog, pc, stack, locals),
    Lt => binary(4, prog, pc, stack, locals),
    Jmp(target) => exec(prog, target, stack, locals),
    Jz(target) =>
      stack.case[i64] {
        Nil => -1,
        Cons(v, s1) =>
          if v == 0 {
            exec(prog, target, s1, locals)
          } else {
            exec(prog, pc + 1, s1, locals)
          }
      },
    Load(slot) => exec(prog, pc + 1, Cons(nth_slot(locals, slot), stack), locals),
    Store(slot) =>
      stack.case[i64] {
        Nil => -1,
        Cons(v, s1) => exec(prog, pc + 1, s1, set_slot(locals, slot, v))
      },
    Dup =>
      stack.case[i64] {
        Nil => -1,
        Cons(v, s1) => exec(prog, pc + 1, Cons(v, Cons(v, s1)), locals)
      },
    Pop =>
      stack.case[i64] {
        Nil => -1,
        Cons(v, s1) => exec(prog, pc + 1, s1, locals)
      },
    Halt =>
      stack.case[i64] {
        Nil => -1,
        Cons(v, s1) => v
      }
  }
}

// Computes acc = (acc * 31 + (i * i - i) % 7) % 1000000007 for i = 0..n-1.
// Slots: 0 = i, 1 = acc, 2 = n.
def program(n: i64): List[Instr] {
  // 0: n
  Cons(Push(n), Cons(Store(2),
  // 2: i = 0
  Cons(Push(0), Cons(Store(0),
  // 4: acc = 0
  Cons(Push(0), Cons(Store(1),
  // 6: if not (i < n) goto 29
  Cons(Load(0), Cons(Load(2), Cons(Lt, Cons(Jz(29),
  // 10: acc * 31
  Cons(Load(1), Cons(Push(31), Cons(Mul,
  // 13: (i * i - i) % 7
  Cons(Load(0), Cons(Dup, Cons(Mul, Cons(Load(0), Cons(Sub, Cons(Push(7), Cons(Mod,
  // 20: acc = (acc * 31 + (i * i - i) % 7) % 1000000007
  Cons(Add, Cons(Push(1000000007), Cons(Mod, Cons(Store(1),
  // 24: i = i + 1
  Cons(Load(0), Cons(Push(1), Cons(Add, Cons(Store(0),
  // 28: loop
  Cons(Jmp(6),
  // 29: return acc
  Cons(Load(1), Cons(Load(0), Cons(Pop, Cons(Halt,
  Nil)))))))))))))))))))))))))))))))))
}

def main_loop(iters: i64, n: i64): i64 {
  let res: i64 = exec(program(n), 0, Nil, Cons(0, Cons(0, Cons(0, Nil))));
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, n)
  }
}

def main(iters: i64, n: i64): i64 {
  main_loop(iters, n)
}
