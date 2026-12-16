(* Binomial heap (Okasaki, Purely Functional Data Structures, Section 3.2):
   a list of binomial trees in increasing order of rank *)

type tree = Node of int * int * tree list

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec make_list n x =
  if n = 0 then []
  else
    let y = lcg x in
    y :: make_list (n - 1) y

let rec rev l acc =
  match l with
    | [] -> acc
    | t :: ts -> rev ts (t :: acc)

let rank (Node (r, _, _)) = r

let root (Node (_, x, _)) = x

let link t1 t2 =
  match (t1, t2) with
    | (Node (r, x1, c1), Node (_, x2, c2)) ->
        if x1 <= x2 then Node (r + 1, x1, t2 :: c1)
        else Node (r + 1, x2, t1 :: c2)

let rec ins_tree t ts =
  match ts with
    | [] -> [t]
    | t2 :: ts2 ->
        if rank t < rank t2 then t :: ts else ins_tree (link t t2) ts2

let insert x ts = ins_tree (Node (0, x, [])) ts

let rec merge ts1 ts2 =
  match (ts1, ts2) with
    | ([], _) -> ts2
    | (_, []) -> ts1
    | (t1 :: ts1r, t2 :: ts2r) ->
        if rank t1 < rank t2 then t1 :: merge ts1r ts2
        else if rank t2 < rank t1 then t2 :: merge ts1 ts2r
        else ins_tree (link t1 t2) (merge ts1r ts2r)

let rec remove_min_tree ts =
  match ts with
    | [] -> (Node (0, -1, []), [])
    | [t] -> (t, [])
    | t :: rest ->
        let (t2, ts2) = remove_min_tree rest in
        if root t <= root t2 then (t, rest) else (t2, t :: ts2)

let find_min ts =
  let (t, _) = remove_min_tree ts in
  root t

let delete_min ts =
  let (Node (_, _, ts1), ts2) = remove_min_tree ts in
  merge (rev ts1 []) ts2

let rec build l h =
  match l with
    | [] -> h
    | x :: xs -> build xs (insert x h)

(* repeatedly remove the minimum, producing the sorted list *)
let rec drain h =
  match h with
    | [] -> []
    | _ :: _ -> find_min h :: drain (delete_min h)

let heap_sort l = drain (build l [])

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
