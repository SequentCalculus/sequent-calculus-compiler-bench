use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

// Stack machine instructions. Binary operations pop b (top) and then a and push
// a OP b; Lt pushes 1 if a < b and 0 otherwise. Jz pops a value and jumps if it is 0.
// Load/Store access local slots; Halt returns the top of the stack.
#[derive(Clone, Copy)]
enum Instr {
    Push(i64),
    Add,
    Sub,
    Mul,
    Mod,
    Lt,
    Jmp(i64),
    Jz(i64),
    Load(i64),
    Store(i64),
    Dup,
    Pop,
    Halt,
}

fn nth_instr(prog: &List<Instr>, i: i64) -> Instr {
    match prog {
        List::Nil => Instr::Halt,
        List::Cons(ins, rest) => {
            if i == 0 {
                *ins
            } else {
                nth_instr(rest, i - 1)
            }
        }
    }
}

fn nth_slot(locals: &List<i64>, i: i64) -> i64 {
    match locals {
        List::Nil => 0,
        List::Cons(x, rest) => {
            if i == 0 {
                *x
            } else {
                nth_slot(rest, i - 1)
            }
        }
    }
}

fn set_slot(locals: &List<i64>, i: i64, v: i64) -> Rc<List<i64>> {
    match locals {
        List::Nil => Rc::new(List::Nil),
        List::Cons(x, rest) => {
            if i == 0 {
                Rc::new(List::Cons(v, rest.clone()))
            } else {
                Rc::new(List::Cons(*x, set_slot(rest, i - 1, v)))
            }
        }
    }
}

// Operation codes: 0 = Add, 1 = Sub, 2 = Mul, 3 = Mod, 4 = Lt.
fn arith(op: i64, a: i64, b: i64) -> i64 {
    if op == 0 {
        a + b
    } else if op == 1 {
        a - b
    } else if op == 2 {
        a * b
    } else if op == 3 {
        a % b
    } else if a < b {
        1
    } else {
        0
    }
}

fn cons(x: i64, xs: Rc<List<i64>>) -> Rc<List<i64>> {
    Rc::new(List::Cons(x, xs))
}

// The interpreter loop; each iteration corresponds to one (tail) call of `exec` in the
// Fun version.
fn exec(prog: &List<Instr>, pc: i64, stack: Rc<List<i64>>, locals: Rc<List<i64>>) -> i64 {
    let mut pc = pc;
    let mut stack = stack;
    let mut locals = locals;
    loop {
        let op = match nth_instr(prog, pc) {
            Instr::Push(v) => {
                stack = cons(v, stack);
                pc += 1;
                continue;
            }
            Instr::Add => 0,
            Instr::Sub => 1,
            Instr::Mul => 2,
            Instr::Mod => 3,
            Instr::Lt => 4,
            Instr::Jmp(target) => {
                pc = target;
                continue;
            }
            Instr::Jz(target) => {
                let (v, s1) = match &*stack {
                    List::Nil => return -1,
                    List::Cons(v, s1) => (*v, s1.clone()),
                };
                stack = s1;
                pc = if v == 0 { target } else { pc + 1 };
                continue;
            }
            Instr::Load(slot) => {
                stack = cons(nth_slot(&locals, slot), stack);
                pc += 1;
                continue;
            }
            Instr::Store(slot) => {
                let (v, s1) = match &*stack {
                    List::Nil => return -1,
                    List::Cons(v, s1) => (*v, s1.clone()),
                };
                stack = s1;
                locals = set_slot(&locals, slot, v);
                pc += 1;
                continue;
            }
            Instr::Dup => {
                let v = match &*stack {
                    List::Nil => return -1,
                    List::Cons(v, _) => *v,
                };
                stack = cons(v, stack);
                pc += 1;
                continue;
            }
            Instr::Pop => {
                let s1 = match &*stack {
                    List::Nil => return -1,
                    List::Cons(_, s1) => s1.clone(),
                };
                stack = s1;
                pc += 1;
                continue;
            }
            Instr::Halt => {
                return match &*stack {
                    List::Nil => -1,
                    List::Cons(v, _) => *v,
                };
            }
        };
        // Binary operation.
        let (b, a, s2) = match &*stack {
            List::Nil => return -1,
            List::Cons(b, s1) => match &**s1 {
                List::Nil => return -1,
                List::Cons(a, s2) => (*b, *a, s2.clone()),
            },
        };
        stack = cons(arith(op, a, b), s2);
        pc += 1;
    }
}

// Computes acc = (acc * 31 + (i * i - i) % 7) % 1000000007 for i = 0..n-1.
// Slots: 0 = i, 1 = acc, 2 = n.
fn program(n: i64) -> List<Instr> {
    let instrs = [
        // 0: n
        Instr::Push(n),
        Instr::Store(2),
        // 2: i = 0
        Instr::Push(0),
        Instr::Store(0),
        // 4: acc = 0
        Instr::Push(0),
        Instr::Store(1),
        // 6: if not (i < n) goto 29
        Instr::Load(0),
        Instr::Load(2),
        Instr::Lt,
        Instr::Jz(29),
        // 10: acc * 31
        Instr::Load(1),
        Instr::Push(31),
        Instr::Mul,
        // 13: (i * i - i) % 7
        Instr::Load(0),
        Instr::Dup,
        Instr::Mul,
        Instr::Load(0),
        Instr::Sub,
        Instr::Push(7),
        Instr::Mod,
        // 20: acc = (acc * 31 + (i * i - i) % 7) % 1000000007
        Instr::Add,
        Instr::Push(1000000007),
        Instr::Mod,
        Instr::Store(1),
        // 24: i = i + 1
        Instr::Load(0),
        Instr::Push(1),
        Instr::Add,
        Instr::Store(0),
        // 28: loop
        Instr::Jmp(6),
        // 29: return acc
        Instr::Load(1),
        Instr::Load(0),
        Instr::Pop,
        Instr::Halt,
    ];
    let mut prog = List::Nil;
    for ins in instrs.iter().rev() {
        prog = List::Cons(*ins, Rc::new(prog));
    }
    prog
}

fn main_loop(iters: u64, n: i64) {
    let locals = cons(0, cons(0, cons(0, Rc::new(List::Nil))));
    let res = exec(&program(n), 0, Rc::new(List::Nil), locals);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, n)
    }
}

fn main() {
    let mut args = std::env::args();
    args.next();
    let iters = args
        .next()
        .expect("Missing Argument iterations")
        .parse::<u64>()
        .expect("Iterations must be a number");
    let n = args
        .next()
        .expect("Missing Argument n")
        .parse::<i64>()
        .expect("n must be a number");
    main_loop(iters, n)
}
