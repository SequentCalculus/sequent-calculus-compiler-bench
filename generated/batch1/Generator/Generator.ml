type tree = Leaf | Node of tree * int * tree

type step = Done | Yield of int * gen
and gen = unit -> step

let rec make n =
  if n = 0 then Leaf
  else
    let t = make (n - 1) in
    Node (t, n, t)

(* CPS traversal: `k` resumes the generator after the subtree `t` is exhausted. *)
let rec iterate t (k : gen) =
  match t with
    | Leaf -> k ()
    | Node (l, v, r) -> iterate l (fun () -> Yield (v, fun () -> iterate r k))

let generate t = iterate t (fun () -> Done)

let rec sum a s =
  match s with
    | Done -> a
    | Yield (v, g) -> sum (a + v) (g ())

let run n = sum 0 (generate (make n))

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
