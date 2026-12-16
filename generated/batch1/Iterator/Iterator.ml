type consumer = int -> int -> int

let rec range l u (c : consumer) acc =
  if l > u then acc
  else range (l + 1) u c (c l acc)

let run n = range 0 n (fun x acc -> acc + x) 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
