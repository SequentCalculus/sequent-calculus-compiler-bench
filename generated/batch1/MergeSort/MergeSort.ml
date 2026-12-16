let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec make_list n x =
  if n = 0 then []
  else
    let y = lcg x in
    y :: make_list (n - 1) y

let rec split l a b =
  match l with
    | [] -> (a, b)
    | x :: xs -> split xs b (x :: a)

let rec merge l1 l2 =
  match (l1, l2) with
    | ([], _) -> l2
    | (_, []) -> l1
    | (x1 :: xs1, x2 :: xs2) ->
        if x1 <= x2
        then x1 :: merge xs1 l2
        else x2 :: merge l1 xs2

let rec merge_sort l =
  match l with
    | [] -> []
    | [_] -> l
    | _ ->
        let (a, b) = split l [] [] in
        merge (merge_sort a) (merge_sort b)

let rec checksum l acc =
  match l with
    | [] -> acc
    | x :: xs -> checksum xs (((acc * 31) + x) mod 1000000007)

let run n =
  let l = make_list n 42 in
  checksum (merge_sort l) 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
