(* Deterministic Miller-Rabin with the bases 2, 3, 5, 7 (correct below 3215031751).
   Counts the primes in [1000000000 - n, 1000000000). All moduli stay below 2^30,
   so every product in powmod and squarings stays below 2^60. *)
let rec powmod b e m =
  if e = 0 then 1
  else
    let h = powmod (b * b mod m) (e / 2) m in
    if e mod 2 = 1 then b * h mod m else h

let rec odd_part d =
  if d mod 2 = 0 then odd_part (d / 2) else d

let rec two_exponent d =
  if d mod 2 = 0 then 1 + two_exponent (d / 2) else 0

(* x <> n - 1; square up to s more times looking for n - 1 *)
let rec squarings x s n =
  if s = 0 then false
  else
    let y = x * x mod n in
    if y = n - 1 then true else squarings y (s - 1) n

(* n - 1 = d * 2^s with d odd *)
let witness_ok a d s n =
  let b = a mod n in
  if b = 0 then true
  else
    let x = powmod b d n in
    if x = 1 || x = n - 1 then true
    else squarings x (s - 1) n

let is_prime n =
  if n < 2 then false
  else if n < 4 then true
  else if n mod 2 = 0 then false
  else
    let d = odd_part (n - 1) in
    let s = two_exponent (n - 1) in
    witness_ok 2 d s n
    && witness_ok 3 d s n
    && witness_ok 5 d s n
    && witness_ok 7 d s n

let rec count_loop i hi acc =
  if i < hi then
    count_loop (i + 1) hi (if is_prime i then acc + 1 else acc)
  else acc

let run n =
  let hi = 1000000000 in
  count_loop (hi - n) hi 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
