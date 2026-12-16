use std::rc::Rc;

// Backtracking with two continuations: the success continuation receives the chosen value and
// the failure continuation, which resumes the search with the remaining choices. Results of all
// successful branches are summed modulo 1000000007.
type Fk = Rc<dyn Fn() -> i64>;
type Sk = Rc<dyn Fn(i64, Fk) -> i64>;

// Nondeterministically choose a number from n down to 1.
fn choice(n: i64, sk: &Sk, fk: &Fk) -> i64 {
    if n < 1 {
        fk()
    } else {
        let sk2 = sk.clone();
        let fk2 = fk.clone();
        sk(n, Rc::new(move || choice(n - 1, &sk2, &fk2)))
    }
}

fn hash(i: i64, j: i64, k: i64) -> i64 {
    ((53 * i) + (2809 * j) + (148877 * k)) % 1000000007
}

fn triple(n: i64, s: i64, fk: &Fk) -> i64 {
    let sk: Sk = Rc::new(move |i, fk1| {
        let sk1: Sk = Rc::new(move |j, fk2| {
            let sk2: Sk = Rc::new(move |k, fk3| {
                if i + j + k == s {
                    (hash(i, j, k) + fk3()) % 1000000007
                } else {
                    fk3()
                }
            });
            choice(j - 1, &sk2, &fk2)
        });
        choice(i - 1, &sk1, &fk1)
    });
    choice(n, &sk, fk)
}

fn run(n: i64, s: i64) -> i64 {
    let fk: Fk = Rc::new(|| 0);
    triple(n, s, &fk)
}

fn main_loop(iters: u64, n: i64, s: i64) {
    let res = run(n, s);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, n, s)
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
    let s = args
        .next()
        .expect("Missing Argument s")
        .parse::<i64>()
        .expect("s must be a number");
    main_loop(iters, n, s)
}
