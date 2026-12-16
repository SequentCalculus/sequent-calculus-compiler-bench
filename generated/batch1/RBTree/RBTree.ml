type color = Red | Black

type tree = Leaf | Node of color * tree * int * bool * tree

let is_red t =
  match t with
    | Node (Red, _, _, _, _) -> true
    | _ -> false

let balance_left l k v r =
  match l with
    | Node (_, Node (Red, lx, kx, vx, rx), ky, vy, ry) ->
        Node (Red, Node (Black, lx, kx, vx, rx), ky, vy, Node (Black, ry, k, v, r))
    | Node (_, ly, ky, vy, Node (Red, lx, kx, vx, rx)) ->
        Node (Red, Node (Black, ly, ky, vy, lx), kx, vx, Node (Black, rx, k, v, r))
    | Node (_, lx, kx, vx, rx) ->
        Node (Black, Node (Red, lx, kx, vx, rx), k, v, r)
    | Leaf -> Leaf

let balance_right l k v r =
  match r with
    | Node (_, Node (Red, lx, kx, vx, rx), ky, vy, ry) ->
        Node (Red, Node (Black, l, k, v, lx), kx, vx, Node (Black, rx, ky, vy, ry))
    | Node (_, lx, kx, vx, Node (Red, ly, ky, vy, ry)) ->
        Node (Red, Node (Black, l, k, v, lx), kx, vx, Node (Black, ly, ky, vy, ry))
    | Node (_, lx, kx, vx, rx) ->
        Node (Black, l, k, v, Node (Red, lx, kx, vx, rx))
    | Leaf -> Leaf

let rec ins t k v =
  match t with
    | Leaf -> Node (Red, Leaf, k, v, Leaf)
    | Node (Red, l, kx, vx, r) ->
        if k < kx then Node (Red, ins l k v, kx, vx, r)
        else if k > kx then Node (Red, l, kx, vx, ins r k v)
        else Node (Red, l, k, v, r)
    | Node (Black, l, kx, vx, r) ->
        if k < kx then
          (if is_red l then balance_left (ins l k v) kx vx r
           else Node (Black, ins l k v, kx, vx, r))
        else if k > kx then
          (if is_red r then balance_right l kx vx (ins r k v)
           else Node (Black, l, kx, vx, ins r k v))
        else Node (Black, l, k, v, r)

let set_black t =
  match t with
    | Node (_, l, k, v, r) -> Node (Black, l, k, v, r)
    | Leaf -> t

let insert t k v = set_black (ins t k v)

let rec count t acc =
  match t with
    | Leaf -> acc
    | Node (_, l, _, v, r) ->
        if v then count r (count l acc + 1) else count r (count l acc)

let rec make_tree_aux n t =
  if n <= 0 then t
  else
    let n1 = n - 1 in
    make_tree_aux n1 (insert t n1 (n1 mod 10 = 0))

let make_tree n = make_tree_aux n Leaf

let run n = count (make_tree n) 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
