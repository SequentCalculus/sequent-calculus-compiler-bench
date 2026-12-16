(* The failure continuation resumes the search with the number of solutions found
   so far; the success continuation receives a complete placement, the count and
   the failure continuation to backtrack with. *)

(* The queen in row `row` is safe from the queens qs placed in the previous columns,
   the first of which is `dist` columns away. *)
let rec safe row dist qs =
  match qs with
    | [] -> true
    | q :: rest ->
      if q = row then false
      else if q = row + dist then false
      else if q = row - dist then false
      else safe row (dist + 1) rest

(* Place queens in columns col..n-1. *)
let rec place col n qs c sk fk =
  if col = n then sk qs c fk
  else try_rows 1 col n qs c sk fk

(* Try rows row..n for column col; the failure continuation of each attempt tries the next row. *)
and try_rows row col n qs c sk fk =
  if n < row then fk c
  else
    let fk2 = fun c2 -> try_rows (row + 1) col n qs c2 sk fk in
    if safe row 1 qs then place (col + 1) n (row :: qs) c sk fk2
    else fk2 c

(* Adds the number of n-queens solutions to c. *)
let queens n c =
  place 0 n [] c (fun _ c2 fk -> fk (c2 + 1)) (fun c2 -> c2)

let rec loop i n acc =
  if i = 0 then acc
  else loop (i - 1) n (queens n acc)

let rec main_loop iters n m =
  let res = loop m n 0 in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n m

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  let m = int_of_string Sys.argv.(3) in
  main_loop iters n m
