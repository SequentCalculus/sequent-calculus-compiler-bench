(* Edit distance of two sequences of length n over the alphabet 0..3 by the
   classic row-by-row DP; each row is an immutable list built from the previous one.
   Pair p in [0, k) uses the LCG seeds 42 + p and 4242 + p (the symbol drawn from
   state x is (x / 65536) % 4); the result is the sum of the k distances. *)
let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec make_seq n x =
  if n = 0 then []
  else
    let y = lcg x in
    ((y / 65536) mod 4) :: make_seq (n - 1) y

let rec init_row j n =
  if n < j then [] else j :: init_row (j + 1) n

let min (a : int) b = if a < b then a else b

let cost a b = if a = b then 0 else 1

(* diag = prev[j - 1], ups = prev[j..], left = cur[j - 1] *)
let rec row_loop a bs diag ups left =
  match bs with
  | [] -> []
  | b :: bs2 ->
      (match ups with
       | [] -> []
       | up :: ups2 ->
           let c = min (min (up + 1) (left + 1)) (diag + cost a b) in
           c :: row_loop a bs2 up ups2 c)

let next_row a bs prev i =
  match prev with
  | [] -> []
  | p0 :: ps -> i :: row_loop a bs p0 ps i

let rec last l =
  match l with
  | [] -> -1
  | [x] -> x
  | _ :: xs -> last xs

let rec rows as_ bs prev i =
  match as_ with
  | [] -> last prev
  | a :: as2 -> rows as2 bs (next_row a bs prev i) (i + 1)

let distance as_ bs n = rows as_ bs (init_row 0 n) 1

let rec pairs_loop p k n acc =
  if p < k then
    let as_ = make_seq n (42 + p) in
    let bs = make_seq n (4242 + p) in
    pairs_loop (p + 1) k n (acc + distance as_ bs n)
  else acc

let run n k = pairs_loop 0 k n 0

let rec main_loop iters n k =
  let res = run n k in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n k

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  let k = int_of_string Sys.argv.(3) in
  main_loop iters n k
