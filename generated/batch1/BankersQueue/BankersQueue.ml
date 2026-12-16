(* Okasaki's banker's queue (strict version): front list, rear list and their lengths,
   with the invariant |rear| <= |front|. *)
type queue = Queue of int * int list * int * int list

let rec rev_loop l acc =
  match l with
    | [] -> acc
    | x :: xs -> rev_loop xs (x :: acc)

let rec append l1 l2 =
  match l1 with
    | [] -> l2
    | x :: xs -> x :: append xs l2

let empty = Queue (0, [], 0, [])

let check lenf f lenr r =
  if lenr <= lenf then Queue (lenf, f, lenr, r)
  else Queue (lenf + lenr, append f (rev_loop r []), 0, [])

let push q x =
  match q with
    | Queue (lenf, f, lenr, r) -> check lenf f (lenr + 1) (x :: r)

let pop q =
  match q with
    | Queue (lenf, f, lenr, r) ->
        (match f with
          | [] -> (-1, q)
          | x :: xs -> (x, check (lenf - 1) xs lenr r))

let length q =
  match q with
    | Queue (lenf, _, _, _) -> lenf

let rec drain q sum =
  if length q = 0 then sum
  else
    let (x, q2) = pop q in
    drain q2 (((sum * 31) + x) mod 1000000007)

let rec loop i n q sum =
  if n < i then drain q sum
  else
    let (x, q2) = pop (push (push q i) (i + 1)) in
    loop (i + 1) n q2 (((sum * 31) + x) mod 1000000007)

let run n = loop 1 n empty 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
