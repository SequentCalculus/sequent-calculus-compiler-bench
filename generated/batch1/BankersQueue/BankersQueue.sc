data List[A] { Nil, Cons(a: A, as: List[A]) }
// Okasaki's banker's queue (strict version): front list, rear list and their lengths,
// with the invariant |rear| <= |front|.
data Queue { Queue(lenf: i64, front: List[i64], lenr: i64, rear: List[i64]) }
data Pop { Pop(x: i64, q: Queue) }

def rev_loop(l: List[i64], acc: List[i64]): List[i64] {
  l.case[i64] {
    Nil => acc,
    Cons(x, xs) => rev_loop(xs, Cons(x, acc))
  }
}

def append(l1: List[i64], l2: List[i64]): List[i64] {
  l1.case[i64] {
    Nil => l2,
    Cons(x, xs) => Cons(x, append(xs, l2))
  }
}

def empty(): Queue {
  Queue(0, Nil, 0, Nil)
}

def check(lenf: i64, f: List[i64], lenr: i64, r: List[i64]): Queue {
  if lenr <= lenf {
    Queue(lenf, f, lenr, r)
  } else {
    Queue(lenf + lenr, append(f, rev_loop(r, Nil)), 0, Nil)
  }
}

def push(q: Queue, x: i64): Queue {
  q.case {
    Queue(lenf, f, lenr, r) => check(lenf, f, lenr + 1, Cons(x, r))
  }
}

def pop(q: Queue): Pop {
  q.case {
    Queue(lenf, f, lenr, r) => f.case[i64] {
      Nil => Pop(-1, q),
      Cons(x, xs) => Pop(x, check(lenf - 1, xs, lenr, r))
    }
  }
}

def length(q: Queue): i64 {
  q.case {
    Queue(lenf, f, lenr, r) => lenf
  }
}

def drain(q: Queue, sum: i64): i64 {
  if length(q) == 0 {
    sum
  } else {
    pop(q).case {
      Pop(x, q2) => drain(q2, ((sum * 31) + x) % 1000000007)
    }
  }
}

def loop(i: i64, n: i64, q: Queue, sum: i64): i64 {
  if n < i {
    drain(q, sum)
  } else {
    pop(push(push(q, i), i + 1)).case {
      Pop(x, q2) => loop(i + 1, n, q2, ((sum * 31) + x) % 1000000007)
    }
  }
}

def run(n: i64): i64 {
  loop(1, n, empty(), 0)
}

def main_loop(iters: i64, n: i64): i64 {
  let res: i64 = run(n);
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
