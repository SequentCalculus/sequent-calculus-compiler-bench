type tree = Leaf | Node of tree * int * tree

type ctx = Top | L of ctx * int * tree | R of tree * int * ctx

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec make d =
  if d = 0 then Leaf
  else Node (make (d - 1), 0, make (d - 1))

let rec sum_tree t =
  match t with
    | Leaf -> 0
    | Node (l, v, r) -> sum_tree l + v + sum_tree r

let incr t =
  match t with
    | Leaf -> Leaf
    | Node (l, v, r) -> Node (l, v + 1, r)

let rec zip_up t c =
  match c with
    | Top -> t
    | L (c1, v, r) -> zip_up (Node (t, v, r)) c1
    | R (l, v, c1) -> zip_up (Node (l, v, t)) c1

let rec go_up m x t c ups =
  match c with
    | Top -> walk (m - 1) x (incr t) Top ups
    | L (c1, v, r) -> walk (m - 1) x (incr (Node (t, v, r))) c1 (ups + 1)
    | R (l, v, c1) -> walk (m - 1) x (incr (Node (l, v, t))) c1 (ups + 1)

and walk m x t c ups =
  if m = 0 then sum_tree (zip_up t c) + ups
  else
    let y = lcg x in
    let dir = y mod 3 in
    if dir = 0 then go_up m y t c ups
    else
      match t with
        | Leaf -> go_up m y t c ups
        | Node (l, v, r) ->
            if dir = 1 then walk (m - 1) y (incr l) (L (c, v, r)) ups
            else walk (m - 1) y (incr r) (R (l, v, c)) ups

let run d m = walk m 42 (make d) Top 0

let rec main_loop iters d m =
  let res = run d m in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) d m

let main =
  let iters = int_of_string Sys.argv.(1) in
  let d = int_of_string Sys.argv.(2) in
  let m = int_of_string Sys.argv.(3) in
  main_loop iters d m
