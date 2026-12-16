type tree = Leaf | Node of tree * int * tree

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec make_list n x =
  if n = 0 then []
  else
    let y = lcg x in
    y :: make_list (n - 1) y

let rec insert x t =
  match t with
    | Leaf -> Node (Leaf, x, Leaf)
    | Node (l, y, r) ->
        if x < y then Node (insert x l, y, r) else Node (l, y, insert x r)

let rec build l t =
  match l with
    | [] -> t
    | x :: xs -> build xs (insert x t)

let rec flatten t acc =
  match t with
    | Leaf -> acc
    | Node (l, y, r) -> flatten l (y :: flatten r acc)

let tree_sort l = flatten (build l Leaf) []

let rec checksum l acc =
  match l with
    | [] -> acc
    | x :: xs -> checksum xs (((acc * 31) + x) mod 1000000007)

let run n =
  let l = make_list n 42 in
  checksum (tree_sort l) 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
