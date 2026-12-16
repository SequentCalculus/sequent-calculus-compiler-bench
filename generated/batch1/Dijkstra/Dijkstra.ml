(* Single-source shortest paths from node 0 with a leftist heap of (dist, node)
   and lazy deletion. The adjacency lists and the distance table are persistent
   binary search trees keyed by node id, both built perfectly balanced over [0, n).
   Graph: node u has m out-edges; the nodes in order 0, 1, ... consume two LCG states
   (seed 42) per edge: x1 gives the target (x1 / 16) % n, x2 the weight ((x2 / 65536) % 100) + 1.
   The result is the sum of the distances of the reachable nodes modulo 1000000007. *)
type edges = ENil | ECons of int * int * edges
type adj_tree = ALeaf | ANode of adj_tree * int * edges * adj_tree
type dist_tree = DLeaf | DNode of dist_tree * int * int * dist_tree
type heap = HLeaf | HNode of int * int * int * heap * heap

let inf = 1000000000

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec skip k x = if k = 0 then x else skip (k - 1) (lcg x)

let rec gen_edges e m n x =
  if e < m then
    let x1 = lcg x in
    let x2 = lcg x1 in
    ECons ((x1 / 16) mod n, ((x2 / 65536) mod 100) + 1, gen_edges (e + 1) m n x2)
  else ENil

(* builds the nodes [lo, hi) in order, starting from LCG state x *)
let rec build_adj lo hi m n x =
  if lo < hi then
    let mid = (lo + hi) / 2 in
    let (left, x1) = build_adj lo mid m n x in
    let es = gen_edges 0 m n x1 in
    let (right, x2) = build_adj (mid + 1) hi m n (skip (2 * m) x1) in
    (ANode (left, mid, es, right), x2)
  else (ALeaf, x)

let rec lookup_adj t k =
  match t with
  | ALeaf -> ENil
  | ANode (left, key, es, right) ->
      if k < key then lookup_adj left k
      else if key < k then lookup_adj right k
      else es

let rec build_dist lo hi =
  if lo < hi then
    let mid = (lo + hi) / 2 in
    DNode (build_dist lo mid, mid, inf, build_dist (mid + 1) hi)
  else DLeaf

let rec lookup_dist t k =
  match t with
  | DLeaf -> inf
  | DNode (left, key, d, right) ->
      if k < key then lookup_dist left k
      else if key < k then lookup_dist right k
      else d

let rec update_dist t k v =
  match t with
  | DLeaf -> DNode (DLeaf, k, v, DLeaf)
  | DNode (left, key, d, right) ->
      if k < key then DNode (update_dist left k v, key, d, right)
      else if key < k then DNode (left, key, d, update_dist right k v)
      else DNode (left, key, v, right)

let rec sum_dist t acc =
  match t with
  | DLeaf -> acc
  | DNode (left, _, d, right) ->
      if d < inf then sum_dist right ((sum_dist left acc + d) mod 1000000007)
      else sum_dist right (sum_dist left acc)

let rank h =
  match h with
  | HLeaf -> 0
  | HNode (r, _, _, _, _) -> r

let make_node d u a b =
  if rank b <= rank a then HNode (rank b + 1, d, u, a, b)
  else HNode (rank a + 1, d, u, b, a)

let rec merge h1 h2 =
  match h1 with
  | HLeaf -> h2
  | HNode (_, d1, u1, l1, rest1) ->
      (match h2 with
       | HLeaf -> h1
       | HNode (_, d2, u2, l2, rest2) ->
           if d1 <= d2 then make_node d1 u1 l1 (merge rest1 h2)
           else make_node d2 u2 l2 (merge h1 rest2))

let insert h d u = merge (HNode (1, d, u, HLeaf, HLeaf)) h

let rec dijkstra h dist adj =
  match h with
  | HLeaf -> dist
  | HNode (_, d, u, left, right) ->
      let rest = merge left right in
      if lookup_dist dist u < d then dijkstra rest dist adj
      else relax (lookup_adj adj u) d rest dist adj

and relax es d h dist adj =
  match es with
  | ENil -> dijkstra h dist adj
  | ECons (v, w, rest) ->
      let nd = d + w in
      if nd < lookup_dist dist v then
        relax rest d (insert h nd v) (update_dist dist v nd) adj
      else relax rest d h dist adj

let run n m =
  let (adj, _) = build_adj 0 n m n 42 in
  let dist = update_dist (build_dist 0 n) 0 0 in
  sum_dist (dijkstra (insert HLeaf 0 0) dist adj) 0

let rec main_loop iters n m =
  let res = run n m in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n m

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  let m = int_of_string Sys.argv.(3) in
  main_loop iters n m
