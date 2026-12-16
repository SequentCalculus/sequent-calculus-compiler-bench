use std::rc::Rc;

#[derive(Clone, Copy)]
enum Token {
    Num(i64),
    Plus,
    Times,
    LParen,
    RParen,
}

enum List<A> {
    Nil,
    Cons(A, Rc<List<A>>),
}

type Tokens = Rc<List<Token>>;

enum ParseResult {
    Fail,
    Ok(i64, Tokens),
}

type Parser = Box<dyn Fn(&Tokens) -> ParseResult>;
type Fun = Box<dyn Fn(i64) -> i64>;
type Fun2 = Box<dyn Fn(i64, i64) -> i64>;

fn modulus() -> i64 {
    1000000007
}

fn lcg(x: i64) -> i64 {
    ((x * 1103515245) + 12345) % 2147483648
}

// Generate a random expression tree with n leaves from seed s and serialize it
// (right to left) onto the token list acc. The operands of `*` are parenthesized
// unless they are numbers.
fn generate(n: i64, s: i64, acc: Tokens) -> Tokens {
    if n == 1 {
        Rc::new(List::Cons(Token::Num((s / 65536) % 1000), acc))
    } else {
        let k = 1 + ((s / 16) % (n - 1));
        if ((s / 65536) % 2) == 0 {
            let right = generate(n - k, lcg(s + 1), acc);
            generate(k, lcg(s), Rc::new(List::Cons(Token::Plus, right)))
        } else {
            let right = gen_paren(n - k, lcg(s + 1), acc);
            gen_paren(k, lcg(s), Rc::new(List::Cons(Token::Times, right)))
        }
    }
}

fn gen_paren(n: i64, s: i64, acc: Tokens) -> Tokens {
    if n == 1 {
        generate(n, s, acc)
    } else {
        let inner = generate(n, s, Rc::new(List::Cons(Token::RParen, acc)));
        Rc::new(List::Cons(Token::LParen, inner))
    }
}

fn token_code(t: &Token) -> i64 {
    match t {
        Token::Num(_) => 0,
        Token::Plus => 1,
        Token::Times => 2,
        Token::LParen => 3,
        Token::RParen => 4,
    }
}

// Primitive parsers

fn number() -> Parser {
    Box::new(|ts: &Tokens| match &**ts {
        List::Nil => ParseResult::Fail,
        List::Cons(t, rest) => match t {
            Token::Num(v) => ParseResult::Ok(*v, rest.clone()),
            Token::Plus => ParseResult::Fail,
            Token::Times => ParseResult::Fail,
            Token::LParen => ParseResult::Fail,
            Token::RParen => ParseResult::Fail,
        },
    })
}

fn symbol(code: i64) -> Parser {
    Box::new(move |ts: &Tokens| match &**ts {
        List::Nil => ParseResult::Fail,
        List::Cons(t, rest) => {
            if token_code(t) == code {
                ParseResult::Ok(0, rest.clone())
            } else {
                ParseResult::Fail
            }
        }
    })
}

// Combinators

fn seq(p: Parser, q: Parser, f: Fun2) -> Parser {
    Box::new(move |ts: &Tokens| match p(ts) {
        ParseResult::Fail => ParseResult::Fail,
        ParseResult::Ok(a, rest1) => match q(&rest1) {
            ParseResult::Fail => ParseResult::Fail,
            ParseResult::Ok(b, rest2) => ParseResult::Ok(f(a, b), rest2),
        },
    })
}

fn alt(p: Parser, q: Parser) -> Parser {
    Box::new(move |ts: &Tokens| match p(ts) {
        ParseResult::Fail => q(ts),
        ParseResult::Ok(v, rest) => ParseResult::Ok(v, rest),
    })
}

fn map(p: Parser, f: Fun) -> Parser {
    Box::new(move |ts: &Tokens| match p(ts) {
        ParseResult::Fail => ParseResult::Fail,
        ParseResult::Ok(v, rest) => ParseResult::Ok(f(v), rest),
    })
}

fn many_loop(p: &Parser, f: &Fun2, acc: i64, ts: &Tokens) -> ParseResult {
    match p(ts) {
        ParseResult::Fail => ParseResult::Ok(acc, ts.clone()),
        ParseResult::Ok(v, rest) => many_loop(p, f, f(acc, v), &rest),
    }
}

// Zero or more repetitions of p, folding the results with f starting from z.
fn many(p: Parser, z: i64, f: Fun2) -> Parser {
    Box::new(move |ts: &Tokens| many_loop(&p, &f, z, ts))
}

fn keep_left() -> Fun2 {
    Box::new(|a, _b| a)
}

fn keep_right() -> Fun2 {
    Box::new(|_a, b| b)
}

fn add_mod() -> Fun2 {
    Box::new(|a, b| (a + b) % modulus())
}

fn mul_mod() -> Fun2 {
    Box::new(|a, b| (a * b) % modulus())
}

// Grammar

// expr = term ('+' term)*
fn expr() -> Parser {
    seq(
        term(),
        many(seq(symbol(1), term(), keep_right()), 0, add_mod()),
        add_mod(),
    )
}

// term = factor ('*' factor)*
fn term() -> Parser {
    seq(
        factor(),
        many(seq(symbol(2), factor(), keep_right()), 1, mul_mod()),
        mul_mod(),
    )
}

// factor = num | '(' expr ')'
fn factor() -> Parser {
    alt(
        map(number(), Box::new(|x| x % modulus())),
        seq(
            symbol(3),
            seq(delayed_expr(), symbol(4), keep_left()),
            keep_right(),
        ),
    )
}

// The recursive reference to expr is delayed until parse time.
fn delayed_expr() -> Parser {
    Box::new(|ts: &Tokens| expr()(ts))
}

fn parse_all(ts: &Tokens) -> i64 {
    match expr()(ts) {
        ParseResult::Fail => -1,
        ParseResult::Ok(v, rest) => match &*rest {
            List::Nil => v,
            List::Cons(_, _) => -1,
        },
    }
}

fn run_loop(i: i64, n: i64, s: i64, acc: i64) -> i64 {
    if i == 0 {
        acc
    } else {
        let s1 = lcg(s);
        let ts = generate(n, s1, Rc::new(List::Nil));
        run_loop(i - 1, n, s1, (acc + parse_all(&ts)) % modulus())
    }
}

fn main_loop(iters: u64, m: i64, n: i64) {
    let res = run_loop(m, n, 42, 0);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, m, n)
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
    let m = args
        .next()
        .expect("Missing Argument m")
        .parse::<i64>()
        .expect("m must be a number");
    let n = args
        .next()
        .expect("Missing Argument n")
        .parse::<i64>()
        .expect("n must be a number");
    main_loop(iters, m, n)
}
