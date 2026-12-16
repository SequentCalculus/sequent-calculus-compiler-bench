let rec from_to m n = if n < m then [] else m :: from_to (m + 1) n

let rec map_list f l =
  match l with
    | [] -> []
    | x :: xs -> f x :: map_list f xs

let rec filter_list p l =
  match l with
    | [] -> []
    | x :: xs -> if p x then x :: filter_list p xs else filter_list p xs

let rec length_list l =
  match l with
    | [] -> 0
    | _ :: xs -> 1 + length_list xs

let rec sum_list l =
  match l with
    | [] -> 0
    | x :: xs -> x + sum_list xs

let rec hcf x y = if y = 0 then x else hcf y (x mod y)

let relprime x y = hcf x y = 1

let euler n = length_list (filter_list (fun y -> relprime n y) (from_to 1 (n - 1)))

let sum_euler n = sum_list (map_list (fun k -> euler k) (from_to 1 n))

let run n = sum_euler n

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
