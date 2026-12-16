type tree = Leaf | Node of tree * tree

let rec make d =
  if d = 0 then Node (Leaf, Leaf)
  else Node (make (d - 1), make (d - 1))

let rec check t =
  match t with
    | Leaf -> 0
    | Node (l, r) -> 1 + check l + check r

let rec pow2 n = if n = 0 then 1 else 2 * pow2 (n - 1)

let rec loop_iters i d acc =
  if i = 0 then acc
  else loop_iters (i - 1) d (acc + check (make d))

let rec loop_depths d min_depth max_depth acc =
  if max_depth < d then acc
  else
    let iters = pow2 (max_depth - d + min_depth) in
    loop_depths (d + 2) min_depth max_depth (acc + loop_iters iters d 0)

let run n =
  let min_depth = 4 in
  let max_depth = max (min_depth + 2) n in
  let stretch = check (make (max_depth + 1)) in
  let long_lived = make max_depth in
  let res = loop_depths min_depth min_depth max_depth 0 in
  stretch + res + check long_lived

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
