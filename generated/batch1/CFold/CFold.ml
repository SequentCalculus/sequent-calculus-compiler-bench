type expr = Var of int | Val of int | Add of expr * expr | Mul of expr * expr

let rec mk_expr n v =
  if n = 0 then (if v = 0 then Var 1 else Val v)
  else Add (mk_expr (n - 1) (v + 1), mk_expr (n - 1) (max (v - 1) 0))

let rec append_add e0 e3 =
  match e0 with
    | Add (e1, e2) -> Add (e1, append_add e2 e3)
    | _ -> Add (e0, e3)

let rec append_mul e0 e3 =
  match e0 with
    | Mul (e1, e2) -> Mul (e1, append_mul e2 e3)
    | _ -> Mul (e0, e3)

let rec reassoc e =
  match e with
    | Add (e1, e2) -> append_add (reassoc e1) (reassoc e2)
    | Mul (e1, e2) -> append_mul (reassoc e1) (reassoc e2)
    | _ -> e

let rec cfold e =
  match e with
    | Add (e1, e2) ->
        let e1' = cfold e1 in
        let e2' = cfold e2 in
        (match (e1', e2') with
          | (Val a, Val b) -> Val (a + b)
          | (Val a, Add (Val b, f)) -> Add (Val (a + b), f)
          | (Val a, Add (f, Val b)) -> Add (Val (a + b), f)
          | _ -> Add (e1', e2'))
    | Mul (e1, e2) ->
        let e1' = cfold e1 in
        let e2' = cfold e2 in
        (match (e1', e2') with
          | (Val a, Val b) -> Val (a * b)
          | (Val a, Mul (Val b, f)) -> Mul (Val (a * b), f)
          | (Val a, Mul (f, Val b)) -> Mul (Val (a * b), f)
          | _ -> Mul (e1', e2'))
    | _ -> e

let rec eval e =
  match e with
    | Var _ -> 0
    | Val v -> v
    | Add (e1, e2) -> eval e1 + eval e2
    | Mul (e1, e2) -> eval e1 * eval e2

let run n =
  let e = mk_expr n 1 in
  eval (cfold (reassoc e))

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
