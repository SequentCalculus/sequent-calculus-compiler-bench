(* Backtracking with two continuations: the success continuation receives the chosen value and
   the failure continuation, which resumes the search with the remaining choices. Results of all
   successful branches are summed modulo 1000000007. *)
type fk = unit -> int
type sk = int -> fk -> int

(* Nondeterministically choose a number from n down to 1. *)
let rec choice n (sk : sk) (fk : fk) =
  if n < 1 then fk ()
  else sk n (fun () -> choice (n - 1) sk fk)

let hash i j k = ((53 * i) + (2809 * j) + (148877 * k)) mod 1000000007

let triple n s (fk : fk) =
  choice n (fun i fk1 ->
    choice (i - 1) (fun j fk2 ->
      choice (j - 1) (fun k fk3 ->
        if i + j + k = s then (hash i j k + fk3 ()) mod 1000000007
        else fk3 ()) fk2) fk1) fk

let run n s = triple n s (fun () -> 0)

let rec main_loop iters n s =
  let res = run n s in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n s

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  let s = int_of_string Sys.argv.(3) in
  main_loop iters n s
