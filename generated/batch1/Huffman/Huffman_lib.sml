structure Huffman = struct
  datatype htree = HLeaf of int | HNode of htree * htree

  datatype pqueue = PNil | PCons of int * htree * pqueue

  datatype table = TNil | TCons of int * int list * table

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  (* skewed symbol in 0..63: product of two 6-bit fields of the LCG state, scaled down *)
  fun sym_of x = (((x div 65536) mod 64) * ((x div 4194304) mod 64)) div 64

  fun make_syms n x =
    if n = 0 then nil
    else
      let val y = lcg x
      in sym_of y :: make_syms (n - 1) y
      end

  fun zeros k = if k = 0 then nil else 0 :: zeros (k - 1)

  fun incr_at l s =
    case l of
         nil => nil
       | c :: cs => if s = 0 then (c + 1) :: cs else c :: incr_at cs (s - 1)

  fun count_syms syms counts =
    case syms of
         nil => counts
       | s :: ss => count_syms ss (incr_at counts s)

  fun pq_insert w t q =
    case q of
         PNil => PCons (w, t, PNil)
       | PCons (w2, t2, rest) =>
           if w2 <= w then PCons (w2, t2, pq_insert w t rest)
           else PCons (w, t, q)

  fun init_queue counts s q =
    case counts of
         nil => q
       | c :: cs =>
           if c = 0 then init_queue cs (s + 1) q
           else init_queue cs (s + 1) (pq_insert c (HLeaf s) q)

  fun build_tree q =
    case q of
         PNil => HLeaf 0
       | PCons (_, t1, PNil) => t1
       | PCons (w1, t1, PCons (w2, t2, rest2)) =>
           build_tree (pq_insert (w1 + w2) (HNode (t1, t2)) rest2)

  (* a lone leaf (n = 0 or a single distinct symbol) gets a dummy sibling, so every code has >= 1 bit *)
  fun ensure_node t =
    case t of
         HLeaf s => HNode (HLeaf s, HLeaf ((s + 1) mod 64))
       | HNode (_, _) => t

  fun rev_loop l acc =
    case l of
         nil => acc
       | x :: xs => rev_loop xs (x :: acc)

  fun rev l = rev_loop l nil

  fun make_table t path acc =
    case t of
         HLeaf s => TCons (s, rev path, acc)
       | HNode (l, r) => make_table l (0 :: path) (make_table r (1 :: path) acc)

  fun lookup_code s tbl =
    case tbl of
         TNil => nil
       | TCons (s2, code, rest) => if s = s2 then code else lookup_code s rest

  fun append_list l1 l2 =
    case l1 of
         nil => l2
       | x :: xs => x :: append_list xs l2

  (* encodes the reversed symbol list back to front, prepending each code *)
  fun encode syms_rev tbl acc =
    case syms_rev of
         nil => acc
       | s :: ss => encode ss tbl (append_list (lookup_code s tbl) acc)

  fun decode bits node root acc =
    case node of
         HLeaf s => decode bits root root (s :: acc)
       | HNode (l, r) =>
           (case bits of
                 nil => rev acc
               | b :: bs =>
                   if b = 0 then decode bs l root acc else decode bs r root acc)

  fun list_len l acc =
    case l of
         nil => acc
       | _ :: xs => list_len xs (acc + 1)

  fun checksum l acc =
    case l of
         nil => acc
       | x :: xs => checksum xs (((acc * 31) + x) mod 1000000007)

  fun run_bench n =
    let val syms = make_syms n 42
        val counts = count_syms syms (zeros 64)
        val tree = ensure_node (build_tree (init_queue counts 0 PNil))
        val tbl = make_table tree nil TNil
        val bits = encode (rev syms) tbl nil
        val decoded = decode bits tree tree nil
    in
      (list_len bits 0 + checksum decoded 0) mod 1000000007
    end

  fun main_loop iters n =
    let val res = run_bench n
    in
      if iters = 1 then
        print ((Int.toString res) ^ "\n")
      else main_loop (iters - 1) n
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val n = valOf (Int.fromString (hd (tl args)))
    in
      main_loop iters n
    end
end
