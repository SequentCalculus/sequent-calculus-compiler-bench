let rec edges i n =
  if i = n then []
  else
    let rest = edges (i + 1) n in
    let e = (i * n) + (((i * i) + 1) mod n) in
    if (i mod 2) = 0 then e :: ((i * n) + ((i + 1) mod n)) :: rest
    else e :: rest

let rec length_list l =
  match l with
    | [] -> 0
    | _ :: xs -> 1 + length_list xs

let rec take_list l k =
  if k = 0 then []
  else
    match l with
      | [] -> []
      | x :: xs -> x :: take_list xs (k - 1)

let rec drop_list l k =
  if k = 0 then l
  else
    match l with
      | [] -> []
      | _ :: xs -> drop_list xs (k - 1)

let rec union_list xs ys =
  match xs with
    | [] -> ys
    | x :: xs2 ->
        (match ys with
          | [] -> xs
          | y :: ys2 ->
              if x < y then x :: union_list xs2 ys
              else if y < x then y :: union_list xs ys2
              else x :: union_list xs2 ys2)

let rec msort l len =
  if len <= 1 then l
  else
    let half = len / 2 in
    union_list (msort (take_list l half) half) (msort (drop_list l half) (len - half))

let rec succs a b es n acc =
  match es with
    | [] -> acc
    | e :: es2 ->
        if (e / n) < b then succs a b es2 n acc
        else if (e / n) = b then ((a * n) + (e mod n)) :: succs a b es2 n acc
        else acc

let rec compose rs es n =
  match rs with
    | [] -> []
    | r :: rs2 -> succs (r / n) (r mod n) es n (compose rs2 es n)

let rec closure r es n len =
  let c = compose r es n in
  let r2 = union_list r (msort c (length_list c)) in
  let len2 = length_list r2 in
  if len2 = len then len else closure r2 es n len2

let run n =
  let e = edges 0 n in
  let es = msort e (length_list e) in
  closure es es n (length_list es)

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
