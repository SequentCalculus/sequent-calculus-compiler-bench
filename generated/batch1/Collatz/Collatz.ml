(* Chain length counts the terms including n and the final 1 (so len(1) = 1). *)
let rec chain_length n =
  if n = 1 then 1
  else if n mod 2 = 0 then 1 + chain_length (n / 2)
  else 1 + chain_length (3 * n + 1)

let rec search i n best_start best_len =
  if i < n then
    let len = chain_length i in
    if best_len < len then search (i + 1) n i len
    else search (i + 1) n best_start best_len
  else best_start * 1000 + best_len

let run n = search 1 n 1 1

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
