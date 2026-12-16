type token = Num of int | Plus | Times | LParen | RParen

type result = Fail | Ok of int * token list

type parser = token list -> result

let modulus = 1000000007

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

(* Generate a random expression tree with n leaves from seed s and serialize it
   (right to left) onto the token list acc. The operands of `*` are parenthesized
   unless they are numbers. *)
let rec gen n s acc =
  if n = 1 then Num ((s / 65536) mod 1000) :: acc
  else
    let k = 1 + ((s / 16) mod (n - 1)) in
    if (s / 65536) mod 2 = 0 then
      gen k (lcg s) (Plus :: gen (n - k) (lcg (s + 1)) acc)
    else
      gen_paren k (lcg s) (Times :: gen_paren (n - k) (lcg (s + 1)) acc)

and gen_paren n s acc =
  if n = 1 then gen n s acc
  else LParen :: gen n s (RParen :: acc)

let token_code t =
  match t with
    | Num _ -> 0
    | Plus -> 1
    | Times -> 2
    | LParen -> 3
    | RParen -> 4

(* Primitive parsers *)

let number () : parser = fun ts ->
  match ts with
    | [] -> Fail
    | t :: rest ->
      (match t with
        | Num v -> Ok (v, rest)
        | Plus -> Fail
        | Times -> Fail
        | LParen -> Fail
        | RParen -> Fail)

let symbol code : parser = fun ts ->
  match ts with
    | [] -> Fail
    | t :: rest -> if token_code t = code then Ok (0, rest) else Fail

(* Combinators *)

let seq (p : parser) (q : parser) f : parser = fun ts ->
  match p ts with
    | Fail -> Fail
    | Ok (a, rest1) ->
      (match q rest1 with
        | Fail -> Fail
        | Ok (b, rest2) -> Ok (f a b, rest2))

let alt (p : parser) (q : parser) : parser = fun ts ->
  match p ts with
    | Fail -> q ts
    | Ok (v, rest) -> Ok (v, rest)

let map (p : parser) f : parser = fun ts ->
  match p ts with
    | Fail -> Fail
    | Ok (v, rest) -> Ok (f v, rest)

let rec many_loop (p : parser) f acc ts =
  match p ts with
    | Fail -> Ok (acc, ts)
    | Ok (v, rest) -> many_loop p f (f acc v) rest

(* Zero or more repetitions of p, folding the results with f starting from z. *)
let many (p : parser) z f : parser = fun ts -> many_loop p f z ts

let keep_left () = fun a _ -> a

let keep_right () = fun _ b -> b

let add_mod () = fun a b -> (a + b) mod modulus

let mul_mod () = fun a b -> (a * b) mod modulus

(* Grammar *)

(* expr = term ('+' term)* *)
let rec expr () : parser =
  seq (term ()) (many (seq (symbol 1) (term ()) (keep_right ())) 0 (add_mod ())) (add_mod ())

(* term = factor ('*' factor)* *)
and term () : parser =
  seq (factor ()) (many (seq (symbol 2) (factor ()) (keep_right ())) 1 (mul_mod ())) (mul_mod ())

(* factor = num | '(' expr ')' *)
and factor () : parser =
  alt
    (map (number ()) (fun x -> x mod modulus))
    (seq (symbol 3) (seq (delayed_expr ()) (symbol 4) (keep_left ())) (keep_right ()))

(* The recursive reference to expr is delayed until parse time. *)
and delayed_expr () : parser = fun ts -> expr () ts

let parse_all ts =
  match expr () ts with
    | Fail -> -1
    | Ok (v, rest) ->
      (match rest with
        | [] -> v
        | _ :: _ -> -1)

let rec loop i n s acc =
  if i = 0 then acc
  else
    let s1 = lcg s in
    loop (i - 1) n s1 ((acc + parse_all (gen n s1 [])) mod modulus)

let rec main_loop iters m n =
  let res = loop m n 42 0 in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) m n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let m = int_of_string Sys.argv.(2) in
  let n = int_of_string Sys.argv.(3) in
  main_loop iters m n
