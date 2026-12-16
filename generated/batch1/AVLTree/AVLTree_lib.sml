structure AVLTree = struct
  datatype tree = Leaf | Node of tree * int * tree * int

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun max a b = if a >= b then a else b

  fun height t =
    case t of
         Leaf => 0
       | Node (_, _, _, h) => h

  fun node l k r = Node (l, k, r, 1 + max (height l) (height r))

  (* rebalance a node whose subtrees differ in height by at most 2 *)
  fun balance l k r =
    if height l > height r + 1 then
      (case l of
            Leaf => node l k r
          | Node (ll, lk, lr, _) =>
              if height ll >= height lr then node ll lk (node lr k r)
              else
                (case lr of
                      Leaf => node l k r
                    | Node (lrl, lrk, lrr, _) => node (node ll lk lrl) lrk (node lrr k r)))
    else if height r > height l + 1 then
      (case r of
            Leaf => node l k r
          | Node (rl, rk, rr, _) =>
              if height rr >= height rl then node (node l k rl) rk rr
              else
                (case rl of
                      Leaf => node l k r
                    | Node (rll, rlk, rlr, _) => node (node l k rll) rlk (node rlr rk rr)))
    else node l k r

  fun insert x t =
    case t of
         Leaf => Node (Leaf, x, Leaf, 1)
       | Node (l, k, r, h) =>
           if x < k then balance (insert x l) k r
           else if x > k then balance l k (insert x r)
           else Node (l, k, r, h)

  fun min_key t =
    case t of
         Leaf => ~1
       | Node (Leaf, k, _, _) => k
       | Node (l, _, _, _) => min_key l

  fun delete_min t =
    case t of
         Leaf => Leaf
       | Node (Leaf, _, r, _) => r
       | Node (l, k, r, _) => balance (delete_min l) k r

  fun delete x t =
    case t of
         Leaf => Leaf
       | Node (l, k, r, _) =>
           if x < k then balance (delete x l) k r
           else if x > k then balance l k (delete x r)
           else
             (case r of
                   Leaf => l
                 | Node _ => balance l (min_key r) (delete_min r))

  fun size t =
    case t of
         Leaf => 0
       | Node (l, _, r, _) => (size l + 1) + size r

  (* insert the keys of the first n LCG values starting after seed x *)
  fun insert_all n x t =
    if n = 0 then t
    else
      let val y = lcg x
      in insert_all (n - 1) y (insert (y mod 1000000) t)
      end

  (* delete the keys of the first n LCG values starting after seed x *)
  fun delete_all n x t =
    if n = 0 then t
    else
      let val y = lcg x
      in delete_all (n - 1) y (delete (y mod 1000000) t)
      end

  fun run_bench n =
    let val t = delete_all (n div 2) 42 (insert_all n 42 Leaf)
    in (size t * 100) + height t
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
