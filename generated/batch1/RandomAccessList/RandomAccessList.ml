type tree = Leaf of int | Node of int * tree * tree

type rlist = RNil | RCons of int * tree * rlist

let ral_cons x ts =
  match ts with
    | RCons (w1, t1, RCons (w2, t2, rest2)) when w1 = w2 ->
        RCons (1 + w1 + w2, Node (x, t1, t2), rest2)
    | _ -> RCons (1, Leaf x, ts)

let rec tree_lookup w i t =
  match t with
    | Leaf x -> if i = 0 then x else 0
    | Node (x, t1, t2) ->
        if i = 0 then x
        else
          let h = w / 2 in
          if i <= h then tree_lookup h (i - 1) t1
          else tree_lookup h (i - 1 - h) t2

let rec tree_update w i y t =
  match t with
    | Leaf _ -> if i = 0 then Leaf y else t
    | Node (x, t1, t2) ->
        if i = 0 then Node (y, t1, t2)
        else
          let h = w / 2 in
          if i <= h then Node (x, tree_update h (i - 1) y t1, t2)
          else Node (x, t1, tree_update h (i - 1 - h) y t2)

let rec ral_lookup i ts =
  match ts with
    | RNil -> 0
    | RCons (w, t, rest) ->
        if i < w then tree_lookup w i t else ral_lookup (i - w) rest

let rec ral_update i y ts =
  match ts with
    | RNil -> RNil
    | RCons (w, t, rest) ->
        if i < w then RCons (w, tree_update w i y t, rest)
        else RCons (w, t, ral_update (i - w) y rest)

let rec build i n ts =
  if i = n then ts else build (i + 1) n (ral_cons i ts)

let rec update_all i n ts =
  if i = n then ts
  else
    let y = ((ral_lookup i ts * 2) + i) mod 1000000007 in
    update_all (i + 1) n (ral_update i y ts)

let rec sum_all i n ts acc =
  if i = n then acc
  else sum_all (i + 1) n ts ((acc + ral_lookup i ts) mod 1000000007)

let run n =
  let ts = build 0 n RNil in
  let ts2 = update_all 0 n ts in
  sum_all 0 n ts2 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
