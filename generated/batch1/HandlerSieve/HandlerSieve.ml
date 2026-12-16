type filter = int -> bool

(* Each prime i found wraps a new filter around `f` that rejects the multiples of i. *)
let rec primes i n a (f : filter) =
  if i > n then a
  else if f i then
    primes (i + 1) n (a + i) (fun e -> if e mod i = 0 then false else f e)
  else primes (i + 1) n a f

let run n = primes 2 n 0 (fun _ -> true)

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
