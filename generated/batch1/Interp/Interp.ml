(* A small lambda calculus with integers; variables are de Bruijn indices.
   Fix body is the recursive function `fix self. \x. body`: inside body, Var 0 is the
   argument x and Var 1 is the function itself. *)
type expr =
  | Lit of int
  | Var of int
  | Lam of expr
  | App of expr * expr
  | Add of expr * expr
  | Sub of expr * expr
  | IfZero of expr * expr * expr
  | Fix of expr

(* Values; closures pair a body with its environment, a list of values. *)
type value = IntV of int | Clo of expr * value list | FixClo of expr * value list

let rec nth env i =
  match env with
    | [] -> IntV 0
    | v :: vs -> if i = 0 then v else nth vs (i - 1)

let as_int v =
  match v with
    | IntV n -> n
    | Clo _ -> 0
    | FixClo _ -> 0

let rec eval e env =
  match e with
    | Lit n -> IntV n
    | Var i -> nth env i
    | Lam body -> Clo (body, env)
    | App (f, a) -> apply (eval f env) (eval a env)
    | Add (a, b) -> IntV (as_int (eval a env) + as_int (eval b env))
    | Sub (a, b) -> IntV (as_int (eval a env) - as_int (eval b env))
    | IfZero (c, t, el) ->
      if as_int (eval c env) = 0 then eval t env else eval el env
    | Fix body -> FixClo (body, env)

and apply f v =
  match f with
    | IntV _ -> IntV 0
    | Clo (body, env) -> eval body (v :: env)
    | FixClo (body, env) -> eval body (v :: f :: env)

(* fix fib. \x. if x == 0 then 0 else if x - 1 == 0 then 1 else fib (x - 1) + fib (x - 2) *)
let fib () =
  Fix
    (IfZero (Var 0,
      Lit 0,
      IfZero (Sub (Var 0, Lit 1),
        Lit 1,
        Add (App (Var 1, Sub (Var 0, Lit 1)), App (Var 1, Sub (Var 0, Lit 2))))))

(* (\fib. fib n) fib *)
let program n = App (Lam (App (Var 0, Lit n)), fib ())

let rec main_loop iters n =
  let res = as_int (eval (program n) []) in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
