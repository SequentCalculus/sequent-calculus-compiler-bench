(* Leftist heap (Okasaki, Purely Functional Data Structures, Section 3.1) *)

type heap = E | T of int * int * heap * heap

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec make_list n x =
  if n = 0 then []
  else
    let y = lcg x in
    y :: make_list (n - 1) y

let rank h =
  match h with
    | E -> 0
    | T (r, _, _, _) -> r

let make_t x a b =
  if rank a >= rank b then T (rank b + 1, x, a, b)
  else T (rank a + 1, x, b, a)

let rec merge h1 h2 =
  match (h1, h2) with
    | (E, _) -> h2
    | (_, E) -> h1
    | (T (_, x, a1, b1), T (_, y, a2, b2)) ->
        if x <= y then make_t x a1 (merge b1 h2)
        else make_t y a2 (merge h1 b2)

let insert x h = merge (T (1, x, E, E)) h

let find_min h =
  match h with
    | E -> -1
    | T (_, x, _, _) -> x

let delete_min h =
  match h with
    | E -> E
    | T (_, _, a, b) -> merge a b

let rec build l h =
  match l with
    | [] -> h
    | x :: xs -> build xs (insert x h)

(* repeatedly remove the minimum, producing the sorted list *)
let rec drain h =
  match h with
    | E -> []
    | T _ -> find_min h :: drain (delete_min h)

let heap_sort l = drain (build l E)

let rec checksum l acc =
  match l with
    | [] -> acc
    | x :: xs -> checksum xs (((acc * 31) + x) mod 1000000007)

let run n =
  let l = make_list n 42 in
  checksum (heap_sort l) 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
