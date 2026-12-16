type move = Move of int * int

(* Moves for transferring n disks from peg `from` to peg `to`, prepended to `acc`. *)
let rec hanoi n from to_ via acc =
  if n = 0 then acc
  else hanoi (n - 1) from via to_ (Move (from, to_) :: hanoi (n - 1) via to_ from acc)

let rec len_loop l acc =
  match l with
    | [] -> acc
    | _ :: ms -> len_loop ms (acc + 1)

let rec checksum l acc =
  match l with
    | [] -> acc
    | Move (from, to_) :: ms -> checksum ms (((acc * 31) + ((from * 3) + to_)) mod 1000000007)

let run n =
  let moves = hanoi n 1 3 2 [] in
  len_loop moves 0 + checksum moves 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
