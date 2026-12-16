let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec make_list n x =
  if n = 0 then []
  else
    let y = lcg x in
    y :: make_list (n - 1) y

let rec partition p l lo hi =
  match l with
    | [] -> (lo, hi)
    | x :: xs ->
        if x < p then partition p xs (x :: lo) hi
        else partition p xs lo (x :: hi)

let rec append_list l1 l2 =
  match l1 with
    | [] -> l2
    | x :: xs -> x :: append_list xs l2

let rec quick_sort l =
  match l with
    | [] -> []
    | p :: xs ->
        let (lo, hi) = partition p xs [] [] in
        append_list (quick_sort lo) (p :: quick_sort hi)

let rec checksum l acc =
  match l with
    | [] -> acc
    | x :: xs -> checksum xs (((acc * 31) + x) mod 1000000007)

let run n =
  let l = make_list n 42 in
  checksum (quick_sort l) 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
