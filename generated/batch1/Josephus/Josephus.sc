data List[A] { Nil, Cons(a: A, as: List[A]) }
// Functional queue: front list and reversed rear list.
data Queue { Queue(front: List[i64], rear: List[i64]) }
data Pop { Pop(x: i64, q: Queue) }

def rev_loop(l: List[i64], acc: List[i64]): List[i64] {
  l.case[i64] {
    Nil => acc,
    Cons(x, xs) => rev_loop(xs, Cons(x, acc))
  }
}

def push(q: Queue, x: i64): Queue {
  q.case {
    Queue(f, r) => Queue(f, Cons(x, r))
  }
}

def pop(q: Queue): Pop {
  q.case {
    Queue(f, r) => f.case[i64] {
      Nil => rev_loop(r, Nil).case[i64] {
        Nil => Pop(-1, q),
        Cons(x, xs) => Pop(x, Queue(xs, Nil))
      },
      Cons(x, xs) => Pop(x, Queue(xs, r))
    }
  }
}

def range(i: i64, n: i64): List[i64] {
  if n < i {
    Nil
  } else {
    Cons(i, range(i + 1, n))
  }
}

// Move the first i people to the back of the queue.
def rotate(q: Queue, i: i64): Queue {
  if i == 0 {
    q
  } else {
    pop(q).case {
      Pop(x, q2) => rotate(push(q2, x), i - 1)
    }
  }
}

// Eliminate every k-th person from a queue of `size` people; returns the survivor.
def survivor(q: Queue, size: i64, k: i64): i64 {
  if size == 1 {
    pop(q).case {
      Pop(x, q2) => x
    }
  } else {
    pop(rotate(q, k - 1)).case {
      Pop(x, q2) => survivor(q2, size - 1, k)
    }
  }
}

// Sum of the survivors for k = 2..kmax.
def sum_survivors(n: i64, k: i64, kmax: i64, acc: i64): i64 {
  if kmax < k {
    acc
  } else {
    sum_survivors(n, k + 1, kmax, acc + survivor(Queue(range(1, n), Nil), n, k))
  }
}

def run(n: i64, kmax: i64): i64 {
  sum_survivors(n, 2, kmax, 0)
}

def main_loop(iters: i64, n: i64, kmax: i64): i64 {
  let res: i64 = run(n, kmax);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, n, kmax)
  }
}

def main(iters: i64, n: i64, kmax: i64): i64 {
  main_loop(iters, n, kmax)
}
