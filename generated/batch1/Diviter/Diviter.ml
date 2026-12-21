exception OddNumber

let rec create_n n =
  if n = 0 then
    []
  else
    () :: (create_n (n - 1))

let rec len l =
  match l with
    | [] -> 0
    | _ :: xs -> 1+(len xs)

let rec iter_div2 l acc =
  match l with
    | [] -> acc
    | (x :: y :: ys) -> iter_div2 ys (x :: acc)
    | _ -> raise OddNumber

let main =
  let n = int_of_string Sys.argv.(1) in
  let res = len (iter_div2 (create_n n) []) in
  print_endline (string_of_int res)
