type step = Done | More of int list * int list

let rec range i n =
  if n < i then [] else i :: range (i + 1) n

let rec append_list l1 l2 =
  match l1 with
    | [] -> l2
    | x :: xs -> x :: append_list xs l2

(* Reverse the first h elements of l (acc collects them reversed). *)
let rec rev_prefix l h acc =
  if h = 0 then append_list acc l
  else
    match l with
      | [] -> acc
      | x :: xs -> rev_prefix xs (h - 1) (x :: acc)

let rec count_flips perm acc =
  match perm with
    | [] -> acc
    | h :: _ ->
        if h = 1 then acc
        else count_flips (rev_prefix perm h []) (acc + 1)

let rec insert_at l j x =
  if j = 0 then x :: l
  else
    match l with
      | [] -> [x]
      | y :: ys -> y :: insert_at ys (j - 1) x

(* Rotate the first m elements of perm to the left by one. *)
let rotate perm m =
  match perm with
    | [] -> []
    | x :: xs -> insert_at xs (m - 1) x

(* Counters for the indices i..r-1 are reset to (index + 1), in front of rest. *)
let rec reset_counts i r rest =
  if i = r then rest else (i + 1) :: reset_counts (i + 1) r rest

(* Next permutation, as in the reference program; counts holds the counters for indices r..n-1. *)
let rec next_perm perm r counts =
  match counts with
    | [] -> Done
    | c :: cs ->
        let p = rotate perm (r + 1) in
        if 1 < c then More (p, reset_counts 1 r ((c - 1) :: cs))
        else next_perm p (r + 1) cs

let rec fannkuch perm counts sign checksum maxflips =
  let flips = count_flips perm 0 in
  let cs = checksum + (sign * flips) in
  let mf = max maxflips flips in
  match next_perm perm 1 counts with
    | Done -> (cs * 100) + mf
    | More (p, c) -> fannkuch p c (- sign) cs mf

let run n = fannkuch (range 1 n) (range 2 n) 1 0 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
