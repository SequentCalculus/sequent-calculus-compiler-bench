use std::rc::Rc;

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

struct Item {
    weight: i64,
    value: i64,
}

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

// n items with weights 1..100 and values 1..1000, drawn from the LCG starting at `seed`.
fn make_items(n: i64, seed: i64) -> List<Item> {
    if n == 0 {
        List::Nil
    } else {
        let x1 = lcg(seed);
        let x2 = lcg(x1);
        List::Cons(
            Item {
                weight: (x1 % 100) + 1,
                value: (x2 % 1000) + 1,
            },
            Rc::new(make_items(n - 1, x2)),
        )
    }
}

fn total_weight(items: &List<Item>, acc: i64) -> i64 {
    match items {
        List::Nil => acc,
        List::Cons(item, rest) => total_weight(rest, acc + item.weight),
    }
}

// Naive 0/1 knapsack: either skip the first item or (if it fits) take it.
fn best(items: &List<Item>, cap: i64) -> i64 {
    match items {
        List::Nil => 0,
        List::Cons(item, rest) => {
            let skip = best(rest, cap);
            if item.weight <= cap {
                std::cmp::max(skip, item.value + best(rest, cap - item.weight))
            } else {
                skip
            }
        }
    }
}

fn run(n: i64) -> i64 {
    let items = make_items(n, 42);
    best(&items, total_weight(&items, 0) / 2)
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
