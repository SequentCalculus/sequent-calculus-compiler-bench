(* The sum over i in [0, n) of mc91(i % 200): half of the arguments take the
   nested recursion (i % 200 <= 100), the other half return immediately. *)
let rec mc91 n =
  if n > 100 then n - 10
  else mc91 (mc91 (n + 11))

let rec sum_loop i n acc =
  if i < n then sum_loop (i + 1) n (acc + mc91 (i mod 200))
  else acc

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
