use std::rc::Rc;

// All-pairs shortest paths on an n-node graph stored as a list of rows.
// The pairs (i, j) in row-major order consume the successive LCG states
// x_1, x_2, ... (x_0 = 42); with r = x / 65536 the weight of (i, j) is
//   0 if i == j, else ((r / 10) % 100) + 1 if r % 10 < 3, else INF (no edge).
// Step k rebuilds the whole matrix as d[i][j] = min(d[i][j], d[i][k] + d[k][j]).
// The result is the sum of all finite distances modulo 1000000007.
enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

const INF: i64 = 1000000000;

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

fn skip(k: i64, x: i64) -> i64 {
    if k == 0 { x } else { skip(k - 1, lcg(x)) }
}

fn weight(i: i64, j: i64, r: i64) -> i64 {
    if i == j {
        0
    } else if r % 10 < 3 {
        ((r / 10) % 100) + 1
    } else {
        INF
    }
}

fn make_row(i: i64, j: i64, n: i64, x: i64) -> List<i64> {
    if j < n {
        let y = lcg(x);
        List::Cons(weight(i, j, y / 65536), Rc::new(make_row(i, j + 1, n, y)))
    } else {
        List::Nil
    }
}

fn make_rows(i: i64, n: i64, x: i64) -> List<List<i64>> {
    if i < n {
        List::Cons(
            make_row(i, 0, n, x),
            Rc::new(make_rows(i + 1, n, skip(n, x))),
        )
    } else {
        List::Nil
    }
}

fn nth(l: &List<i64>, k: i64) -> i64 {
    match l {
        List::Nil => -1,
        List::Cons(x, xs) => {
            if k == 0 {
                *x
            } else {
                nth(xs, k - 1)
            }
        }
    }
}

fn nth_row(m: &List<List<i64>>, k: i64) -> &List<i64> {
    match m {
        List::Nil => panic!("row index out of range"),
        List::Cons(row, rows) => {
            if k == 0 {
                row
            } else {
                nth_row(rows, k - 1)
            }
        }
    }
}

// zip row i with row k
fn relax_row(row: &List<i64>, dik: i64, rowk: &List<i64>) -> List<i64> {
    match row {
        List::Nil => List::Nil,
        List::Cons(dij, rest) => match rowk {
            List::Nil => List::Nil,
            List::Cons(dkj, rowk2) => List::Cons(
                std::cmp::min(*dij, dik + dkj),
                Rc::new(relax_row(rest, dik, rowk2)),
            ),
        },
    }
}

// map over the rows; d[i][k] is column k of row i
fn relax_rows(m: &List<List<i64>>, rowk: &List<i64>, k: i64) -> List<List<i64>> {
    match m {
        List::Nil => List::Nil,
        List::Cons(row, rows) => List::Cons(
            relax_row(row, nth(row, k), rowk),
            Rc::new(relax_rows(rows, rowk, k)),
        ),
    }
}

fn fw_loop(k: i64, n: i64, m: List<List<i64>>) -> List<List<i64>> {
    if k < n {
        let next = relax_rows(&m, nth_row(&m, k), k);
        // free the old matrix before recursing (rustc does not eliminate tail calls)
        drop(m);
        fw_loop(k + 1, n, next)
    } else {
        m
    }
}

fn sum_row(row: &List<i64>, acc: i64) -> i64 {
    match row {
        List::Nil => acc,
        List::Cons(d, rest) => {
            if *d < INF {
                sum_row(rest, (acc + d) % 1000000007)
            } else {
                sum_row(rest, acc)
            }
        }
    }
}

fn sum_rows(m: &List<List<i64>>, acc: i64) -> i64 {
    match m {
        List::Nil => acc,
        List::Cons(row, rows) => sum_rows(rows, sum_row(row, acc)),
    }
}

fn run(n: i64) -> i64 {
    let m = make_rows(0, n, 42);
    sum_rows(&fw_loop(0, n, m), 0)
}

fn main_loop(iters: u64, n: i64) {
    let res = run(n);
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
