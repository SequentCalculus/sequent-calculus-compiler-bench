type htree = HLeaf of int | HNode of htree * htree

type pqueue = PNil | PCons of int * htree * pqueue

type table = TNil | TCons of int * int list * table

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

(* skewed symbol in 0..63: product of two 6-bit fields of the LCG state, scaled down *)
let sym_of x = (((x / 65536) mod 64) * ((x / 4194304) mod 64)) / 64

let rec make_syms n x =
  if n = 0 then []
  else
    let y = lcg x in
    sym_of y :: make_syms (n - 1) y

let rec zeros k = if k = 0 then [] else 0 :: zeros (k - 1)

let rec incr_at l s =
  match l with
    | [] -> []
    | c :: cs -> if s = 0 then (c + 1) :: cs else c :: incr_at cs (s - 1)

let rec count_syms syms counts =
  match syms with
    | [] -> counts
    | s :: ss -> count_syms ss (incr_at counts s)

let rec pq_insert w t q =
  match q with
    | PNil -> PCons (w, t, PNil)
    | PCons (w2, t2, rest) ->
        if w2 <= w then PCons (w2, t2, pq_insert w t rest)
        else PCons (w, t, q)

let rec init_queue counts s q =
  match counts with
    | [] -> q
    | c :: cs ->
        if c = 0 then init_queue cs (s + 1) q
        else init_queue cs (s + 1) (pq_insert c (HLeaf s) q)

let rec build_tree q =
  match q with
    | PNil -> HLeaf 0
    | PCons (_, t1, PNil) -> t1
    | PCons (w1, t1, PCons (w2, t2, rest2)) ->
        build_tree (pq_insert (w1 + w2) (HNode (t1, t2)) rest2)

(* a lone leaf (n = 0 or a single distinct symbol) gets a dummy sibling, so every code has >= 1 bit *)
let ensure_node t =
  match t with
    | HLeaf s -> HNode (HLeaf s, HLeaf ((s + 1) mod 64))
    | HNode (_, _) -> t

let rec rev_loop l acc =
  match l with
    | [] -> acc
    | x :: xs -> rev_loop xs (x :: acc)

let rev l = rev_loop l []

let rec make_table t path acc =
  match t with
    | HLeaf s -> TCons (s, rev path, acc)
    | HNode (l, r) -> make_table l (0 :: path) (make_table r (1 :: path) acc)

let rec lookup_code s tbl =
  match tbl with
    | TNil -> []
    | TCons (s2, code, rest) -> if s = s2 then code else lookup_code s rest

let rec append_list l1 l2 =
  match l1 with
    | [] -> l2
    | x :: xs -> x :: append_list xs l2

(* encodes the reversed symbol list back to front, prepending each code *)
let rec encode syms_rev tbl acc =
  match syms_rev with
    | [] -> acc
    | s :: ss -> encode ss tbl (append_list (lookup_code s tbl) acc)

let rec decode bits node root acc =
  match node with
    | HLeaf s -> decode bits root root (s :: acc)
    | HNode (l, r) ->
        (match bits with
          | [] -> rev acc
          | b :: bs ->
              if b = 0 then decode bs l root acc else decode bs r root acc)

let rec list_len l acc =
  match l with
    | [] -> acc
    | _ :: xs -> list_len xs (acc + 1)

let rec checksum l acc =
  match l with
    | [] -> acc
    | x :: xs -> checksum xs (((acc * 31) + x) mod 1000000007)

let run n =
  let syms = make_syms n 42 in
  let counts = count_syms syms (zeros 64) in
  let tree = ensure_node (build_tree (init_queue counts 0 PNil)) in
  let tbl = make_table tree [] TNil in
  let bits = encode (rev syms) tbl [] in
  let decoded = decode bits tree tree [] in
  (list_len bits 0 + checksum decoded 0) mod 1000000007

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
