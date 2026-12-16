// Richard Bird's Sudoku solver ("Functional Pearl: A program to solve Sudoku", JFP 2006).
// A matrix is a list of rows; the choices matrix holds a list of candidate digits per cell.
use std::rc::Rc;

#[derive(Clone)]
enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

fn cons<A>(x: A, l: List<A>) -> List<A> {
    List::Cons(x, Rc::new(l))
}

type Cell = List<i64>;
type Row = List<Cell>;
type Matrix = List<Row>;
type Grid = List<List<i64>>;

// ---- puzzles (81 cells, 0 = blank) ----

#[allow(clippy::too_many_arguments)]
fn row(
    a: i64,
    b: i64,
    c: i64,
    d: i64,
    e: i64,
    f: i64,
    g: i64,
    h: i64,
    i: i64,
    rest: List<i64>,
) -> List<i64> {
    cons(
        a,
        cons(
            b,
            cons(
                c,
                cons(d, cons(e, cons(f, cons(g, cons(h, cons(i, rest)))))),
            ),
        ),
    )
}

// Example puzzle from the Wikipedia article "Sudoku" (public domain).
#[rustfmt::skip]
fn puzzle1() -> List<i64> {
    row(5, 3, 0, 0, 7, 0, 0, 0, 0,
    row(6, 0, 0, 1, 9, 5, 0, 0, 0,
    row(0, 9, 8, 0, 0, 0, 0, 6, 0,
    row(8, 0, 0, 0, 6, 0, 0, 0, 3,
    row(4, 0, 0, 8, 0, 3, 0, 0, 1,
    row(7, 0, 0, 0, 2, 0, 0, 0, 6,
    row(0, 6, 0, 0, 0, 0, 2, 8, 0,
    row(0, 0, 0, 4, 1, 9, 0, 0, 5,
    row(0, 0, 0, 0, 8, 0, 0, 7, 9, List::Nil)))))))))
}

// Project Euler problem 96, grid 01 (also the first example in Norvig's "Solving Every Sudoku Puzzle").
#[rustfmt::skip]
fn puzzle2() -> List<i64> {
    row(0, 0, 3, 0, 2, 0, 6, 0, 0,
    row(9, 0, 0, 3, 0, 5, 0, 0, 1,
    row(0, 0, 1, 8, 0, 6, 4, 0, 0,
    row(0, 0, 8, 1, 0, 2, 9, 0, 0,
    row(7, 0, 0, 0, 0, 0, 0, 0, 8,
    row(0, 0, 6, 7, 0, 8, 2, 0, 0,
    row(0, 0, 2, 6, 0, 9, 5, 0, 0,
    row(8, 0, 0, 2, 0, 3, 0, 0, 9,
    row(0, 0, 5, 0, 1, 0, 3, 0, 0, List::Nil)))))))))
}

// First puzzle of the "top95" collection (the second example in Norvig's essay).
#[rustfmt::skip]
fn puzzle3() -> List<i64> {
    row(4, 0, 0, 0, 0, 0, 8, 0, 5,
    row(0, 3, 0, 0, 0, 0, 0, 0, 0,
    row(0, 0, 0, 7, 0, 0, 0, 0, 0,
    row(0, 2, 0, 0, 0, 0, 0, 6, 0,
    row(0, 0, 0, 0, 8, 0, 4, 0, 0,
    row(0, 0, 0, 0, 1, 0, 0, 0, 0,
    row(0, 0, 0, 6, 0, 3, 0, 7, 0,
    row(5, 0, 0, 2, 0, 0, 0, 0, 0,
    row(1, 0, 4, 0, 0, 0, 0, 0, 0, List::Nil)))))))))
}

fn puzzles() -> List<List<i64>> {
    cons(puzzle1(), cons(puzzle2(), cons(puzzle3(), List::Nil)))
}

// Renames the digits (d -> ((d + r) % 9) + 1) so that every repetition r solves a different
// but equally hard puzzle.
fn relabel(p: &List<i64>, r: i64) -> List<i64> {
    match p {
        List::Nil => List::Nil,
        List::Cons(d, ds) => {
            if *d == 0 {
                cons(0, relabel(ds, r))
            } else {
                cons(((d + r) % 9) + 1, relabel(ds, r))
            }
        }
    }
}

// ---- generic list functions ----

fn take_n<A: Clone>(l: &List<A>, k: i64) -> List<A> {
    if k == 0 {
        List::Nil
    } else {
        match l {
            List::Nil => List::Nil,
            List::Cons(x, xs) => cons(x.clone(), take_n(xs, k - 1)),
        }
    }
}

fn drop_n<A: Clone>(l: &List<A>, k: i64) -> List<A> {
    if k == 0 {
        l.clone()
    } else {
        match l {
            List::Nil => List::Nil,
            List::Cons(_, xs) => drop_n(xs, k - 1),
        }
    }
}

fn append_list<A: Clone>(l1: &List<A>, l2: List<A>) -> List<A> {
    match l1 {
        List::Nil => l2,
        List::Cons(x, xs) => cons(x.clone(), append_list(xs, l2)),
    }
}

fn concat_all<A: Clone>(l: &List<List<A>>) -> List<A> {
    match l {
        List::Nil => List::Nil,
        List::Cons(x, xs) => append_list(x, concat_all(xs)),
    }
}

fn map_concat<A: Clone>(l: &List<List<List<A>>>) -> List<List<A>> {
    match l {
        List::Nil => List::Nil,
        List::Cons(x, xs) => cons(concat_all(x), map_concat(xs)),
    }
}

fn chop<A: Clone>(k: i64, l: &List<A>) -> List<List<A>> {
    match l {
        List::Nil => List::Nil,
        List::Cons(_, _) => cons(take_n(l, k), chop(k, &drop_n(l, k))),
    }
}

fn map_chop<A: Clone>(k: i64, l: &List<List<A>>) -> List<List<List<A>>> {
    match l {
        List::Nil => List::Nil,
        List::Cons(x, xs) => cons(chop(k, x), map_chop(k, xs)),
    }
}

// ---- rows, columns and boxes ----

fn singletons<A: Clone>(l: &List<A>) -> List<List<A>> {
    match l {
        List::Nil => List::Nil,
        List::Cons(x, xs) => cons(cons(x.clone(), List::Nil), singletons(xs)),
    }
}

fn zip_cons<A: Clone>(l: &List<A>, m: &List<List<A>>) -> List<List<A>> {
    match l {
        List::Nil => List::Nil,
        List::Cons(x, xs) => match m {
            List::Nil => List::Nil,
            List::Cons(r, rs) => cons(cons(x.clone(), r.clone()), zip_cons(xs, rs)),
        },
    }
}

fn cols<A: Clone>(m: &List<List<A>>) -> List<List<A>> {
    match m {
        List::Nil => List::Nil,
        List::Cons(xs, xss) => match **xss {
            List::Nil => singletons(xs),
            List::Cons(_, _) => zip_cons(xs, &cols(xss)),
        },
    }
}

fn map_cols<A: Clone>(l: &List<List<List<A>>>) -> List<List<List<A>>> {
    match l {
        List::Nil => List::Nil,
        List::Cons(x, xs) => cons(cols(x), map_cols(xs)),
    }
}

// boxs = unpack . map cols . pack
fn boxs<A: Clone>(m: &List<List<A>>) -> List<List<A>> {
    map_concat(&concat_all(&map_cols(&chop(3, &map_chop(3, m)))))
}

// ---- choices and pruning ----

fn digits_from(i: i64) -> List<i64> {
    if 9 < i {
        List::Nil
    } else {
        cons(i, digits_from(i + 1))
    }
}

fn choice_row(r: &List<i64>) -> Row {
    match r {
        List::Nil => List::Nil,
        List::Cons(d, ds) => {
            if *d == 0 {
                cons(digits_from(1), choice_row(ds))
            } else {
                cons(cons(*d, List::Nil), choice_row(ds))
            }
        }
    }
}

fn choices(g: &Grid) -> Matrix {
    match g {
        List::Nil => List::Nil,
        List::Cons(r, rs) => cons(choice_row(r), choices(rs)),
    }
}

// The digits of the fixed (singleton) cells of a row.
fn singles(r: &Row) -> List<i64> {
    match r {
        List::Nil => List::Nil,
        List::Cons(c, cs) => match c {
            List::Nil => singles(cs),
            List::Cons(d, ds) => match **ds {
                List::Nil => cons(*d, singles(cs)),
                List::Cons(_, _) => singles(cs),
            },
        },
    }
}

fn remove_one(y: i64, xs: &List<i64>) -> List<i64> {
    match xs {
        List::Nil => List::Nil,
        List::Cons(x, rest) => {
            if *x == y {
                (**rest).clone()
            } else {
                cons(*x, remove_one(y, rest))
            }
        }
    }
}

// xs \\ ys
fn diff(xs: List<i64>, ys: &List<i64>) -> List<i64> {
    match ys {
        List::Nil => xs,
        List::Cons(y, rest) => diff(remove_one(*y, &xs), rest),
    }
}

fn minus(xs: &Cell, ys: &List<i64>) -> Cell {
    match xs {
        List::Cons(_, rest) if matches!(**rest, List::Nil) => xs.clone(),
        _ => diff(xs.clone(), ys),
    }
}

fn reduce_with(r: &Row, s: &List<i64>) -> Row {
    match r {
        List::Nil => List::Nil,
        List::Cons(c, cs) => cons(minus(c, s), reduce_with(cs, s)),
    }
}

fn reduce_row(r: &Row) -> Row {
    reduce_with(r, &singles(r))
}

fn map_reduce(m: &Matrix) -> Matrix {
    match m {
        List::Nil => List::Nil,
        List::Cons(r, rs) => cons(reduce_row(r), map_reduce(rs)),
    }
}

// prune = pruneBy boxs . pruneBy cols . pruneBy rows, with pruneBy f = f . map reduce . f
fn prune(m: &Matrix) -> Matrix {
    let m1 = map_reduce(m);
    let m2 = cols(&map_reduce(&cols(&m1)));
    boxs(&map_reduce(&boxs(&m2)))
}

// ---- search ----

fn is_member(x: i64, l: &List<i64>) -> bool {
    match l {
        List::Nil => false,
        List::Cons(y, ys) => {
            if x == *y {
                true
            } else {
                is_member(x, ys)
            }
        }
    }
}

fn nodups(l: &List<i64>) -> bool {
    match l {
        List::Nil => true,
        List::Cons(x, xs) => {
            if is_member(*x, xs) {
                false
            } else {
                nodups(xs)
            }
        }
    }
}

fn all_consistent(m: &Matrix) -> bool {
    match m {
        List::Nil => true,
        List::Cons(r, rs) => {
            if nodups(&singles(r)) {
                all_consistent(rs)
            } else {
                false
            }
        }
    }
}

fn safe(m: &Matrix) -> bool {
    if all_consistent(m) {
        if all_consistent(&cols(m)) {
            all_consistent(&boxs(m))
        } else {
            false
        }
    } else {
        false
    }
}

fn void_row(r: &Row) -> bool {
    match r {
        List::Nil => false,
        List::Cons(c, cs) => match c {
            List::Nil => true,
            List::Cons(_, _) => void_row(cs),
        },
    }
}

fn is_void(m: &Matrix) -> bool {
    match m {
        List::Nil => false,
        List::Cons(r, rs) => {
            if void_row(r) {
                true
            } else {
                is_void(rs)
            }
        }
    }
}

fn blocked(m: &Matrix) -> bool {
    if is_void(m) {
        true
    } else if safe(m) {
        false
    } else {
        true
    }
}

fn len(l: &List<i64>) -> i64 {
    match l {
        List::Nil => 0,
        List::Cons(_, xs) => 1 + len(xs),
    }
}

fn complete_row(r: &Row) -> bool {
    match r {
        List::Nil => true,
        List::Cons(c, cs) => {
            if len(c) == 1 {
                complete_row(cs)
            } else {
                false
            }
        }
    }
}

fn complete(m: &Matrix) -> bool {
    match m {
        List::Nil => true,
        List::Cons(r, rs) => {
            if complete_row(r) {
                complete(rs)
            } else {
                false
            }
        }
    }
}

// minimum (filter (/= 1) (map length (concat m))), starting from acc
fn min_count_row(r: &Row, acc: i64) -> i64 {
    match r {
        List::Nil => acc,
        List::Cons(c, cs) => {
            let n = len(c);
            if n == 1 {
                min_count_row(cs, acc)
            } else if n < acc {
                min_count_row(cs, n)
            } else {
                min_count_row(cs, acc)
            }
        }
    }
}

fn min_count(m: &Matrix, acc: i64) -> i64 {
    match m {
        List::Nil => acc,
        List::Cons(r, rs) => min_count(rs, min_count_row(r, acc)),
    }
}

fn has_best(r: &Row, n: i64) -> bool {
    match r {
        List::Nil => false,
        List::Cons(c, cs) => {
            if len(c) == n {
                true
            } else {
                has_best(cs, n)
            }
        }
    }
}

fn cons_each<A: Clone>(x: &A, l: &List<List<A>>) -> List<List<A>> {
    match l {
        List::Nil => List::Nil,
        List::Cons(y, ys) => cons(cons(x.clone(), y.clone()), cons_each(x, ys)),
    }
}

// One row per candidate digit d of the cell: [d] : rest
fn fix_cell(ds: &Cell, rest: &Row) -> List<Row> {
    match ds {
        List::Nil => List::Nil,
        List::Cons(d, more) => cons(
            cons(cons(*d, List::Nil), rest.clone()),
            fix_cell(more, rest),
        ),
    }
}

fn expand_row(r: &Row, n: i64) -> List<Row> {
    match r {
        List::Nil => List::Nil,
        List::Cons(c, cs) => {
            if len(c) == n {
                fix_cell(c, cs)
            } else {
                cons_each(c, &expand_row(cs, n))
            }
        }
    }
}

// One list per element x of l: x : rest
fn with_tail<A: Clone>(l: &List<A>, rest: &List<A>) -> List<List<A>> {
    match l {
        List::Nil => List::Nil,
        List::Cons(x, xs) => cons(cons(x.clone(), rest.clone()), with_tail(xs, rest)),
    }
}

fn expand_rows(m: &Matrix, n: i64) -> List<Matrix> {
    match m {
        List::Nil => List::Nil,
        List::Cons(r, rs) => {
            if has_best(r, n) {
                with_tail(&expand_row(r, n), rs)
            } else {
                cons_each(r, &expand_rows(rs, n))
            }
        }
    }
}

// Expand the first cell with the fewest (> 1) choices.
fn expand(m: &Matrix) -> List<Matrix> {
    expand_rows(m, min_count(m, 10))
}

fn collapse_row(r: &Row) -> List<i64> {
    match r {
        List::Nil => List::Nil,
        List::Cons(c, cs) => match c {
            List::Nil => cons(0, collapse_row(cs)),
            List::Cons(d, _) => cons(*d, collapse_row(cs)),
        },
    }
}

fn collapse(m: &Matrix) -> Grid {
    match m {
        List::Nil => List::Nil,
        List::Cons(r, rs) => cons(collapse_row(r), collapse(rs)),
    }
}

fn search(m: &Matrix) -> List<Grid> {
    if blocked(m) {
        List::Nil
    } else if complete(m) {
        cons(collapse(m), List::Nil)
    } else {
        search_each(&expand(m))
    }
}

fn search_each(ms: &List<Matrix>) -> List<Grid> {
    match ms {
        List::Nil => List::Nil,
        List::Cons(m, rest) => append_list(&search(&prune(m)), search_each(rest)),
    }
}

fn solve(g: &Grid) -> List<Grid> {
    search(&prune(&choices(g)))
}

// ---- benchmark driver ----

fn checksum_row(r: &List<i64>, acc: i64) -> i64 {
    match r {
        List::Nil => acc,
        List::Cons(d, ds) => checksum_row(ds, ((acc * 31) + d) % 1000000007),
    }
}

fn checksum_grid(g: &Grid, acc: i64) -> i64 {
    match g {
        List::Nil => acc,
        List::Cons(r, rs) => checksum_grid(rs, checksum_row(r, acc)),
    }
}

fn checksum_grids(gs: &List<Grid>, acc: i64) -> i64 {
    match gs {
        List::Nil => acc,
        List::Cons(g, rest) => checksum_grids(rest, checksum_grid(g, acc)),
    }
}

fn solve_all(ps: &List<List<i64>>, r: i64, acc: i64) -> i64 {
    match ps {
        List::Nil => acc,
        List::Cons(p, rest) => solve_all(
            rest,
            r,
            checksum_grids(&solve(&chop(9, &relabel(p, r))), acc),
        ),
    }
}

fn run_loop(r: i64, n: i64, ps: &List<List<i64>>, acc: i64) -> i64 {
    if n < r {
        acc
    } else {
        run_loop(r + 1, n, ps, solve_all(ps, r, acc))
    }
}

fn run(n: i64) -> i64 {
    run_loop(1, n, &puzzles(), 0)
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
