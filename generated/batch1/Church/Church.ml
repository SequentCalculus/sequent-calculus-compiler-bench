type church = (int -> int) -> int -> int

let zero : church = fun f x -> x

let succ (n : church) : church = fun f x -> f (n f x)

let add (m : church) (n : church) : church = fun f x -> m f (n f x)

let mul (m : church) (n : church) : church = fun f x -> m (fun y -> n f y) x

let rec from_int i : church =
  if i = 0 then zero else succ (from_int (i - 1))

let to_int (n : church) = n (fun x -> x + 1) 0

let rec loop i acc =
  if i = 0 then acc
  else
    let c = from_int i in
    loop (i - 1) (acc + to_int (add (mul c c) c))

let rec main_loop iters n =
  let res = loop n 0 in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
