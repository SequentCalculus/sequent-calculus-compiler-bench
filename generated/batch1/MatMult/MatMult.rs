use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

fn make_row(i: i64, j: i64, n: i64) -> List<i64> {
    if j == n {
        List::Nil
    } else {
        List::Cons(lcg((i * n) + j) % 100, Rc::new(make_row(i, j + 1, n)))
    }
}

fn make_matrix(i: i64, n: i64) -> List<Rc<List<i64>>> {
    if i == n {
        List::Nil
    } else {
        List::Cons(Rc::new(make_row(i, 0, n)), Rc::new(make_matrix(i + 1, n)))
    }
}

fn heads(m: &List<Rc<List<i64>>>) -> List<i64> {
    match m {
        List::Nil => List::Nil,
        List::Cons(row, rows) => match row.as_ref() {
            List::Nil => heads(rows),
            List::Cons(x, _) => List::Cons(*x, Rc::new(heads(rows))),
        },
    }
}

fn tails(m: &List<Rc<List<i64>>>) -> List<Rc<List<i64>>> {
    match m {
        List::Nil => List::Nil,
        List::Cons(row, rows) => match row.as_ref() {
            List::Nil => tails(rows),
            List::Cons(_, xs) => List::Cons(xs.clone(), Rc::new(tails(rows))),
        },
    }
}

fn transpose(m: &List<Rc<List<i64>>>) -> List<Rc<List<i64>>> {
    match m {
        List::Nil => List::Nil,
        List::Cons(row, _) => match row.as_ref() {
            List::Nil => List::Nil,
            List::Cons(_, _) => List::Cons(Rc::new(heads(m)), Rc::new(transpose(&tails(m)))),
        },
    }
}

fn dot(xs: &List<i64>, ys: &List<i64>, acc: i64) -> i64 {
    match xs {
        List::Nil => acc,
        List::Cons(x, xs2) => match ys {
            List::Nil => acc,
            List::Cons(y, ys2) => dot(xs2, ys2, acc + (x * y)),
        },
    }
}

fn mult_row(row: &List<i64>, cols: &List<Rc<List<i64>>>) -> List<i64> {
    match cols {
        List::Nil => List::Nil,
        List::Cons(col, cols2) => List::Cons(dot(row, col, 0), Rc::new(mult_row(row, cols2))),
    }
}

fn mult_rows(rows: &List<Rc<List<i64>>>, cols: &List<Rc<List<i64>>>) -> List<Rc<List<i64>>> {
    match rows {
        List::Nil => List::Nil,
        List::Cons(row, rows2) => List::Cons(
            Rc::new(mult_row(row, cols)),
            Rc::new(mult_rows(rows2, cols)),
        ),
    }
}

fn mult(a: &List<Rc<List<i64>>>, b: &List<Rc<List<i64>>>) -> List<Rc<List<i64>>> {
    mult_rows(a, &transpose(b))
}

fn sum_row(row: &List<i64>, acc: i64) -> i64 {
    match row {
        List::Nil => acc,
        List::Cons(x, xs) => sum_row(xs, (acc + x) % 1000000007),
    }
}

fn sum_matrix(m: &List<Rc<List<i64>>>, acc: i64) -> i64 {
    match m {
        List::Nil => acc,
        List::Cons(row, rows) => sum_matrix(rows, sum_row(row, acc)),
    }
}

fn run(n: i64) -> i64 {
    let a = make_matrix(0, n);
    sum_matrix(&mult(&a, &a), 0)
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
