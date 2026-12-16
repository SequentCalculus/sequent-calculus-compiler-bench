let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec make_row i j n =
  if j = n then [] else (lcg ((i * n) + j) mod 100) :: make_row i (j + 1) n

let rec make_matrix i n =
  if i = n then [] else make_row i 0 n :: make_matrix (i + 1) n

let rec heads m =
  match m with
    | [] -> []
    | row :: rows ->
        (match row with
          | [] -> heads rows
          | x :: _ -> x :: heads rows)

let rec tails m =
  match m with
    | [] -> []
    | row :: rows ->
        (match row with
          | [] -> tails rows
          | _ :: xs -> xs :: tails rows)

let rec transpose m =
  match m with
    | [] -> []
    | row :: _ ->
        (match row with
          | [] -> []
          | _ :: _ -> heads m :: transpose (tails m))

let rec dot xs ys acc =
  match xs with
    | [] -> acc
    | x :: xs2 ->
        (match ys with
          | [] -> acc
          | y :: ys2 -> dot xs2 ys2 (acc + (x * y)))

let rec mult_row row cols =
  match cols with
    | [] -> []
    | col :: cols2 -> dot row col 0 :: mult_row row cols2

let rec mult_rows rows cols =
  match rows with
    | [] -> []
    | row :: rows2 -> mult_row row cols :: mult_rows rows2 cols

let mult a b = mult_rows a (transpose b)

let rec sum_row row acc =
  match row with
    | [] -> acc
    | x :: xs -> sum_row xs ((acc + x) mod 1000000007)

let rec sum_matrix m acc =
  match m with
    | [] -> acc
    | row :: rows -> sum_matrix rows (sum_row row acc)

let run n =
  let a = make_matrix 0 n in
  sum_matrix (mult a a) 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
