(* Splay heap (Okasaki, Purely Functional Data Structures, Section 5.4) *)

type heap = E | T of heap * int * heap

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec make_list n x =
  if n = 0 then []
  else
    let y = lcg x in
    y :: make_list (n - 1) y

let rec partition pivot t =
  match t with
    | E -> (E, E)
    | T (a, x, b) ->
        if x <= pivot then
          (match b with
            | E -> (t, E)
            | T (b1, y, b2) ->
                if y <= pivot then
                  let (small, big) = partition pivot b2 in
                  (T (T (a, x, b1), y, small), big)
                else
                  let (small, big) = partition pivot b1 in
                  (T (a, x, small), T (big, y, b2)))
        else
          (match a with
            | E -> (E, t)
            | T (a1, y, a2) ->
                if y <= pivot then
                  let (small, big) = partition pivot a2 in
                  (T (a1, y, small), T (big, x, b))
                else
                  let (small, big) = partition pivot a1 in
                  (small, T (big, y, T (a2, x, b))))

let insert x t =
  let (a, b) = partition x t in
  T (a, x, b)

let rec find_min t =
  match t with
    | E -> -1
    | T (E, x, _) -> x
    | T (a, _, _) -> find_min a

let rec delete_min t =
  match t with
    | E -> E
    | T (E, _, c) -> c
    | T (T (E, _, b), y, c) -> T (b, y, c)
    | T (T (a, x, b), y, c) -> T (delete_min a, x, T (b, y, c))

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
