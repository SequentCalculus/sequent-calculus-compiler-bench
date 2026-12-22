data List[A] { Nil, Cons(a: A, as: List[A]) }
data Move { Move(from: i64, to: i64) }

// Moves for transferring n disks from peg `from` to peg `to`, prepended to `acc`.
def hanoi(n: i64, from: i64, to: i64, via: i64, acc: List[Move]): List[Move] {
  if n == 0 {
    acc
  } else {
    hanoi(n - 1, from, via, to, Cons(Move(from, to), hanoi(n - 1, via, to, from, acc)))
  }
}

def len_loop(l: List[Move], acc: i64): i64 {
  l.case[Move] {
    Nil => acc,
    Cons(m, ms) => len_loop(ms, acc + 1)
  }
}

def checksum(l: List[Move], acc: i64): i64 {
  l.case[Move] {
    Nil => acc,
    Cons(m, ms) => m.case {
      Move(from, to) => checksum(ms, ((acc * 31) + ((from * 3) + to)) % 1000000007)
    }
  }
}

def run(n: i64): i64 {
  let moves: List[Move] = hanoi(n, 1, 3, 2, Nil);
  len_loop(moves, 0) + checksum(moves, 0)
}

def main(n: i64): i64 {
  let res: i64 = run(n);
  println_i64(res);
  0
}
