exception Return of int

let rec enumerate i =
  if i < 0 then [] else i :: enumerate (i - 1)

let rec product xs i =
  match xs with
    | [] -> 0
    | y :: ys -> if y = 0 then raise (Return i) else y * product ys i

let run_product xs i =
  try product xs i with Return r -> r

let rec loop i xs acc =
  if i = 0 then acc
  else loop (i - 1) xs (acc + run_product xs i)

let run n =
  let xs = enumerate 1000 in
  loop n xs 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
