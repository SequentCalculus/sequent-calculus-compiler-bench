use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

// Failure continuation: resumes the search with the number of solutions found so far.
type FailK = Rc<dyn Fn(i64) -> i64>;
// Success continuation: receives a complete placement, the count and the failure
// continuation to backtrack with.
type SuccK = Rc<dyn Fn(&Rc<List<i64>>, i64, &FailK) -> i64>;

// The queen in row `row` is safe from the queens qs placed in the previous columns,
// the first of which is `dist` columns away.
fn safe(row: i64, dist: i64, qs: &List<i64>) -> bool {
    match qs {
        List::Nil => true,
        List::Cons(q, rest) => {
            if *q == row {
                false
            } else if *q == row + dist {
                false
            } else if *q == row - dist {
                false
            } else {
                safe(row, dist + 1, rest)
            }
        }
    }
}

// Place queens in columns col..n-1.
fn place(col: i64, n: i64, qs: Rc<List<i64>>, c: i64, sk: SuccK, fk: FailK) -> i64 {
    if col == n {
        sk(&qs, c, &fk)
    } else {
        try_rows(1, col, n, qs, c, sk, fk)
    }
}

// Try rows row..n for column col; the failure continuation of each attempt tries the next row.
fn try_rows(row: i64, col: i64, n: i64, qs: Rc<List<i64>>, c: i64, sk: SuccK, fk: FailK) -> i64 {
    if n < row {
        fk(c)
    } else {
        let is_safe = safe(row, 1, &qs);
        let qs2 = qs.clone();
        let sk2 = sk.clone();
        let fk2: FailK =
            Rc::new(move |c2| try_rows(row + 1, col, n, qs2.clone(), c2, sk2.clone(), fk.clone()));
        if is_safe {
            place(col + 1, n, Rc::new(List::Cons(row, qs)), c, sk, fk2)
        } else {
            fk2(c)
        }
    }
}

// Adds the number of n-queens solutions to c.
fn queens(n: i64, c: i64) -> i64 {
    place(
        0,
        n,
        Rc::new(List::Nil),
        c,
        Rc::new(|_qs, c2, fk| fk(c2 + 1)),
        Rc::new(|c2| c2),
    )
}

fn run_loop(i: i64, n: i64, acc: i64) -> i64 {
    if i == 0 {
        acc
    } else {
        run_loop(i - 1, n, queens(n, acc))
    }
}

fn main_loop(iters: u64, n: i64, m: i64) {
    let res = run_loop(m, n, 0);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, n, m)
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
    let m = args
        .next()
        .expect("Missing Argument m")
        .parse::<i64>()
        .expect("m must be a number");
    main_loop(iters, n, m)
}
