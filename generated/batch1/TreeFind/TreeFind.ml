exception Found of int

type tree = Leaf | Node of tree * int * tree

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

(* Complete binary tree of depth d; the node with seed s holds the value
   (s / 65536) mod 10000 and its children get the seeds lcg(s) and lcg(s + 1). *)
let rec make d s =
  if d = 0 then Leaf
  else Node (make (d - 1) (lcg s), (s / 65536) mod 10000, make (d - 1) (lcg (s + 1)))

(* Depth-first search that raises Found with value + depth at the first node
   holding the target; returns 0 if the target is not in the tree. *)
let rec find t target depth =
  match t with
    | Leaf -> 0
    | Node (l, v, r) ->
      if v = target then raise (Found (v + depth))
      else
        let a = find l target (depth + 1) in
        a + find r target (depth + 1)

let search t target =
  try find t target 0 with Found r -> r

let rec loop q t s acc =
  if q = 0 then acc
  else
    let s1 = lcg s in
    loop (q - 1) t s1 (acc + search t (s1 mod 1000))

let run d m =
  let t = make d (lcg 42) in
  loop m t 42 0

let rec main_loop iters d m =
  let res = run d m in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) d m

let main =
  let iters = int_of_string Sys.argv.(1) in
  let d = int_of_string Sys.argv.(2) in
  let m = int_of_string Sys.argv.(3) in
  main_loop iters d m
