let modulus = 1000000007

let rec append_zero l =
  match l with
    | [] -> [0]
    | x :: xs -> x :: append_zero xs

let rec zip_add xs ys =
  match (xs, ys) with
    | ([], _) -> []
    | (_, []) -> []
    | (x :: xs2, y :: ys2) -> ((x + y) mod modulus) :: zip_add xs2 ys2

let next_row row = zip_add (0 :: row) (append_zero row)

let rec checksum_loop l acc =
  match l with
    | [] -> acc
    | x :: xs -> checksum_loop xs (((acc * 31) + x) mod modulus)

let checksum l = checksum_loop l 0

let rec rows_loop i n row acc =
  let acc2 = (acc + checksum row) mod modulus in
  if i = n then acc2
  else rows_loop (i + 1) n (next_row row) acc2

let run n = rows_loop 0 n [1] 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
