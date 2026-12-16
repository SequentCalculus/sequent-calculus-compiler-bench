structure Dijkstra = struct
  (* Single-source shortest paths from node 0 with a leftist heap of (dist, node)
     and lazy deletion. The adjacency lists and the distance table are persistent
     binary search trees keyed by node id, both built perfectly balanced over [0, n).
     Graph: node u has m out-edges; the nodes in order 0, 1, ... consume two LCG states
     (seed 42) per edge: x1 gives the target (x1 / 16) % n, x2 the weight ((x2 / 65536) % 100) + 1.
     The result is the sum of the distances of the reachable nodes modulo 1000000007. *)
  datatype edges = ENil | ECons of int * int * edges
  datatype adj_tree = ALeaf | ANode of adj_tree * int * edges * adj_tree
  datatype dist_tree = DLeaf | DNode of dist_tree * int * int * dist_tree
  datatype heap = HLeaf | HNode of int * int * int * heap * heap

  val inf = 1000000000

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun skip k x = if k = 0 then x else skip (k - 1) (lcg x)

  fun gen_edges e m n x =
    if e < m then
      let val x1 = lcg x
          val x2 = lcg x1
      in
        ECons ((x1 div 16) mod n, ((x2 div 65536) mod 100) + 1, gen_edges (e + 1) m n x2)
      end
    else ENil

  (* builds the nodes [lo, hi) in order, starting from LCG state x *)
  fun build_adj lo hi m n x =
    if lo < hi then
      let val mid = (lo + hi) div 2
          val (left, x1) = build_adj lo mid m n x
          val es = gen_edges 0 m n x1
          val (right, x2) = build_adj (mid + 1) hi m n (skip (2 * m) x1)
      in
        (ANode (left, mid, es, right), x2)
      end
    else (ALeaf, x)

  fun lookup_adj t k =
    case t of
         ALeaf => ENil
       | ANode (left, key, es, right) =>
           if k < key then lookup_adj left k
           else if key < k then lookup_adj right k
           else es

  fun build_dist lo hi =
    if lo < hi then
      let val mid = (lo + hi) div 2
      in
        DNode (build_dist lo mid, mid, inf, build_dist (mid + 1) hi)
      end
    else DLeaf

  fun lookup_dist t k =
    case t of
         DLeaf => inf
       | DNode (left, key, d, right) =>
           if k < key then lookup_dist left k
           else if key < k then lookup_dist right k
           else d

  fun update_dist t k v =
    case t of
         DLeaf => DNode (DLeaf, k, v, DLeaf)
       | DNode (left, key, d, right) =>
           if k < key then DNode (update_dist left k v, key, d, right)
           else if key < k then DNode (left, key, d, update_dist right k v)
           else DNode (left, key, v, right)

  fun sum_dist t acc =
    case t of
         DLeaf => acc
       | DNode (left, _, d, right) =>
           if d < inf then sum_dist right ((sum_dist left acc + d) mod 1000000007)
           else sum_dist right (sum_dist left acc)

  fun rank h =
    case h of
         HLeaf => 0
       | HNode (r, _, _, _, _) => r

  fun make_node d u a b =
    if rank b <= rank a then HNode (rank b + 1, d, u, a, b)
    else HNode (rank a + 1, d, u, b, a)

  fun merge h1 h2 =
    case h1 of
         HLeaf => h2
       | HNode (_, d1, u1, l1, rest1) =>
           (case h2 of
                 HLeaf => h1
               | HNode (_, d2, u2, l2, rest2) =>
                   if d1 <= d2 then make_node d1 u1 l1 (merge rest1 h2)
                   else make_node d2 u2 l2 (merge h1 rest2))

  fun insert h d u = merge (HNode (1, d, u, HLeaf, HLeaf)) h

  fun dijkstra h dist adj =
    case h of
         HLeaf => dist
       | HNode (_, d, u, left, right) =>
           let val rest = merge left right
           in
             if lookup_dist dist u < d then dijkstra rest dist adj
             else relax (lookup_adj adj u) d rest dist adj
           end

  and relax es d h dist adj =
    case es of
         ENil => dijkstra h dist adj
       | ECons (v, w, rest) =>
           let val nd = d + w
           in
             if nd < lookup_dist dist v then
               relax rest d (insert h nd v) (update_dist dist v nd) adj
             else relax rest d h dist adj
           end

  fun run_bench n m =
    let val (adj, _) = build_adj 0 n m n 42
        val dist = update_dist (build_dist 0 n) 0 0
    in
      sum_dist (dijkstra (insert HLeaf 0 0) dist adj) 0
    end

  fun main_loop iters n m =
    let val res = run_bench n m
    in
      if iters = 1 then
        print ((Int.toString res) ^ "\n")
      else main_loop (iters - 1) n m
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val n = valOf (Int.fromString (hd (tl args)))
        val m = valOf (Int.fromString (hd (tl (tl args))))
    in
      main_loop iters n m
    end
end
