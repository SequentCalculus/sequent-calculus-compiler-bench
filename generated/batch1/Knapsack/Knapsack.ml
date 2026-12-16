type item = Item of int * int

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

(* n items with weights 1..100 and values 1..1000, drawn from the LCG starting at `seed`. *)
let rec make_items n seed =
  if n = 0 then []
  else
    let x1 = lcg seed in
    let x2 = lcg x1 in
    Item ((x1 mod 100) + 1, (x2 mod 1000) + 1) :: make_items (n - 1) x2

let rec total_weight items acc =
  match items with
    | [] -> acc
    | Item (w, _) :: rest -> total_weight rest (acc + w)

(* Naive 0/1 knapsack: either skip the first item or (if it fits) take it. *)
let rec best items cap =
  match items with
    | [] -> 0
    | Item (w, v) :: rest ->
        let skip = best rest cap in
        if w <= cap then max skip (v + best rest (cap - w))
        else skip

let run n =
  let items = make_items n 42 in
  best items (total_weight items 0 / 2)

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
