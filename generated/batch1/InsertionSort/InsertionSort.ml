let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec make_list n x =
  if n = 0 then []
  else
    let y = lcg x in
    y :: make_list (n - 1) y

let rec insert x l =
  match l with
    | [] -> [x]
    | y :: ys -> if x <= y then x :: l else y :: insert x ys

let rec sort_loop l acc =
  match l with
    | [] -> acc
    | x :: xs -> sort_loop xs (insert x acc)

let insertion_sort l = sort_loop l []

let rec checksum l acc =
  match l with
    | [] -> acc
    | x :: xs -> checksum xs (((acc * 31) + x) mod 1000000007)

let run n =
  let l = make_list n 42 in
  checksum (insertion_sort l) 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
