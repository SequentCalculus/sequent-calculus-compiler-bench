(* Hofstadter Female and Male sequences by naive mutual recursion.
   The result is the sum over i in [0, n] of f(i) + m(i). *)
let rec f n =
  if n = 0 then 1
  else n - m (f (n - 1))

and m n =
  if n = 0 then 0
  else n - f (m (n - 1))

let rec sum_loop i n acc =
  if n < i then acc
  else sum_loop (i + 1) n (acc + (f i + m i))

let run n = sum_loop 0 n 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
