use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

#[derive(Clone, Copy)]
struct Pos {
    x: i64,
    y: i64,
}

#[derive(Clone, Copy)]
struct Scored {
    d: i64,
    p: Pos,
}

fn nil<A>() -> Rc<List<A>> {
    Rc::new(List::Nil)
}

fn cons<A>(x: A, xs: Rc<List<A>>) -> Rc<List<A>> {
    Rc::new(List::Cons(x, xs))
}

// the knight moves in a fixed order (used to break ties)
fn moves() -> Rc<List<Pos>> {
    let deltas = [
        (1, 2),
        (2, 1),
        (2, -1),
        (1, -2),
        (-1, -2),
        (-2, -1),
        (-2, 1),
        (-1, 2),
    ];
    let mut ms = nil();
    for &(x, y) in deltas.iter().rev() {
        ms = cons(Pos { x, y }, ms);
    }
    ms
}

fn member(x: i64, y: i64, l: &Rc<List<Pos>>) -> bool {
    match &**l {
        List::Nil => false,
        List::Cons(p, ps) => {
            if p.x == x && p.y == y {
                true
            } else {
                member(x, y, ps)
            }
        }
    }
}

fn on_board(n: i64, x: i64, y: i64) -> bool {
    !(x < 1 || y < 1 || n < x || n < y)
}

// unvisited squares reachable from (x, y), in move order
fn candidates(
    n: i64,
    x: i64,
    y: i64,
    ms: &Rc<List<Pos>>,
    visited: &Rc<List<Pos>>,
) -> Rc<List<Pos>> {
    match &**ms {
        List::Nil => nil(),
        List::Cons(m, rest) => {
            let qx = x + m.x;
            let qy = y + m.y;
            if on_board(n, qx, qy) && !member(qx, qy, visited) {
                cons(Pos { x: qx, y: qy }, candidates(n, x, y, rest, visited))
            } else {
                candidates(n, x, y, rest, visited)
            }
        }
    }
}

fn length(l: &Rc<List<Pos>>) -> i64 {
    match &**l {
        List::Nil => 0,
        List::Cons(_, ps) => 1 + length(ps),
    }
}

// number of onward moves from q
fn degree(n: i64, q: Pos, visited: &Rc<List<Pos>>) -> i64 {
    length(&candidates(n, q.x, q.y, &moves(), visited))
}

// stable insertion by degree
fn insert(s: Scored, l: &Rc<List<Scored>>) -> Rc<List<Scored>> {
    match &**l {
        List::Nil => cons(s, nil()),
        List::Cons(h, t) => {
            if h.d <= s.d {
                cons(*h, insert(s, t))
            } else {
                cons(s, l.clone())
            }
        }
    }
}

fn sort_loop(
    n: i64,
    cs: &Rc<List<Pos>>,
    visited: &Rc<List<Pos>>,
    acc: Rc<List<Scored>>,
) -> Rc<List<Scored>> {
    match &**cs {
        List::Nil => acc,
        List::Cons(q, qs) => sort_loop(
            n,
            qs,
            visited,
            insert(
                Scored {
                    d: degree(n, *q, visited),
                    p: *q,
                },
                &acc,
            ),
        ),
    }
}

// Warnsdorff ordering of the next squares
fn next_moves(n: i64, p: Pos, visited: &Rc<List<Pos>>) -> Rc<List<Scored>> {
    sort_loop(
        n,
        &candidates(n, p.x, p.y, &moves(), visited),
        visited,
        nil(),
    )
}

fn try_moves(
    n: i64,
    l: &Rc<List<Scored>>,
    visited: &Rc<List<Pos>>,
    count: i64,
) -> Option<Rc<List<Pos>>> {
    match &**l {
        List::Nil => None,
        List::Cons(s, rest) => match dfs(n, s.p, cons(s.p, visited.clone()), count + 1) {
            None => try_moves(n, rest, visited, count),
            Some(t) => Some(t),
        },
    }
}

// depth-first search with backtracking; visited is the path in reverse order
fn dfs(n: i64, p: Pos, visited: Rc<List<Pos>>, count: i64) -> Option<Rc<List<Pos>>> {
    if count == n * n {
        Some(visited)
    } else {
        try_moves(n, &next_moves(n, p, &visited), &visited, count)
    }
}

fn rev_loop(l: &Rc<List<Pos>>, acc: Rc<List<Pos>>) -> Rc<List<Pos>> {
    match &**l {
        List::Nil => acc,
        List::Cons(p, ps) => rev_loop(ps, cons(*p, acc)),
    }
}

fn checksum(n: i64, l: &Rc<List<Pos>>, acc: i64) -> i64 {
    match &**l {
        List::Nil => acc,
        List::Cons(p, ps) => checksum(n, ps, (acc * 31 + (p.x * n + p.y)) % 1000000007),
    }
}

fn knights(n: i64) -> i64 {
    let start = Pos { x: 1, y: 1 };
    match dfs(n, start, cons(start, nil()), 1) {
        None => 0,
        Some(t) => checksum(n, &rev_loop(&t, nil()), 0),
    }
}

fn main_loop(iters: u64, n: i64) {
    let res = knights(n);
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
