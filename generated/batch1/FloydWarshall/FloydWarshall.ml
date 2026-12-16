(* All-pairs shortest paths on an n-node graph stored as a list of rows.
   The pairs (i, j) in row-major order consume the successive LCG states
   x_1, x_2, ... (x_0 = 42); with r = x / 65536 the weight of (i, j) is
     0 if i == j, else ((r / 10) % 100) + 1 if r % 10 < 3, else INF (no edge).
   Step k rebuilds the whole matrix as d[i][j] = min(d[i][j], d[i][k] + d[k][j]).
   The result is the sum of all finite distances modulo 1000000007. *)
let inf = 1000000000

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec skip k x = if k = 0 then x else skip (k - 1) (lcg x)

let weight i j r =
  if i = j then 0
  else if r mod 10 < 3 then ((r / 10) mod 100) + 1
  else inf

let rec make_row i j n x =
  if j < n then
    let y = lcg x in
    weight i j (y / 65536) :: make_row i (j + 1) n y
  else []

let rec make_rows i n x =
  if i < n then make_row i 0 n x :: make_rows (i + 1) n (skip n x)
  else []

let min (a : int) b = if a < b then a else b

let rec nth l k =
  match l with
  | [] -> -1
  | x :: xs -> if k = 0 then x else nth xs (k - 1)

let rec nth_row m k =
  match m with
  | [] -> []
  | row :: rows -> if k = 0 then row else nth_row rows (k - 1)

(* zip row i with row k *)
let rec relax_row row dik rowk =
  match row with
  | [] -> []
  | dij :: rest ->
      (match rowk with
       | [] -> []
       | dkj :: rowk2 -> min dij (dik + dkj) :: relax_row rest dik rowk2)

(* map over the rows; d[i][k] is column k of row i *)
let rec relax_rows m rowk k =
  match m with
  | [] -> []
  | row :: rows -> relax_row row (nth row k) rowk :: relax_rows rows rowk k

let rec fw_loop k n m =
  if k < n then fw_loop (k + 1) n (relax_rows m (nth_row m k) k)
  else m

let rec sum_row row acc =
  match row with
  | [] -> acc
  | d :: rest ->
      if d < inf then sum_row rest ((acc + d) mod 1000000007)
      else sum_row rest acc

let rec sum_rows m acc =
  match m with
  | [] -> acc
  | row :: rows -> sum_rows rows (sum_row row acc)

let run n =
  let m = make_rows 0 n 42 in
  sum_rows (fw_loop 0 n m) 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
