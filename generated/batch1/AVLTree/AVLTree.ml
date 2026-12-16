type tree = Leaf | Node of tree * int * tree * int

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let max a b = if a >= b then a else b

let height t =
  match t with
    | Leaf -> 0
    | Node (_, _, _, h) -> h

let node l k r = Node (l, k, r, 1 + max (height l) (height r))

(* rebalance a node whose subtrees differ in height by at most 2 *)
let balance l k r =
  if height l > height r + 1 then
    match l with
      | Leaf -> node l k r
      | Node (ll, lk, lr, _) ->
          if height ll >= height lr then node ll lk (node lr k r)
          else
            (match lr with
              | Leaf -> node l k r
              | Node (lrl, lrk, lrr, _) -> node (node ll lk lrl) lrk (node lrr k r))
  else if height r > height l + 1 then
    match r with
      | Leaf -> node l k r
      | Node (rl, rk, rr, _) ->
          if height rr >= height rl then node (node l k rl) rk rr
          else
            (match rl with
              | Leaf -> node l k r
              | Node (rll, rlk, rlr, _) -> node (node l k rll) rlk (node rlr rk rr))
  else node l k r

let rec insert x t =
  match t with
    | Leaf -> Node (Leaf, x, Leaf, 1)
    | Node (l, k, r, h) ->
        if x < k then balance (insert x l) k r
        else if x > k then balance l k (insert x r)
        else Node (l, k, r, h)

let rec min_key t =
  match t with
    | Leaf -> -1
    | Node (Leaf, k, _, _) -> k
    | Node (l, _, _, _) -> min_key l

let rec delete_min t =
  match t with
    | Leaf -> Leaf
    | Node (Leaf, _, r, _) -> r
    | Node (l, k, r, _) -> balance (delete_min l) k r

let rec delete x t =
  match t with
    | Leaf -> Leaf
    | Node (l, k, r, _) ->
        if x < k then balance (delete x l) k r
        else if x > k then balance l k (delete x r)
        else
          (match r with
            | Leaf -> l
            | Node _ -> balance l (min_key r) (delete_min r))

let rec size t =
  match t with
    | Leaf -> 0
    | Node (l, _, r, _) -> (size l + 1) + size r

(* insert the keys of the first n LCG values starting after seed x *)
let rec insert_all n x t =
  if n = 0 then t
  else
    let y = lcg x in
    insert_all (n - 1) y (insert (y mod 1000000) t)

(* delete the keys of the first n LCG values starting after seed x *)
let rec delete_all n x t =
  if n = 0 then t
  else
    let y = lcg x in
    delete_all (n - 1) y (delete (y mod 1000000) t)

let run n =
  let t = delete_all (n / 2) 42 (insert_all n 42 Leaf) in
  (size t * 100) + height t

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
