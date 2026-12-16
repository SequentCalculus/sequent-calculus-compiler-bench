type nat = Z | S of nat

let rec plus x y =
  match x with
    | Z -> y
    | S xp -> S (plus xp y)

let rec mul x y =
  match y with
    | Z -> Z
    | S yp -> plus (mul x yp) x

let rec exp x y =
  match y with
    | Z -> S Z
    | S yp -> mul x (exp x yp)

let rec from_int i = if i < 1 then Z else S (from_int (i - 1))

let rec to_int n =
  match n with
    | Z -> 0
    | S m -> 1 + to_int m

let run n = to_int (exp (from_int 3) (from_int n))

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
