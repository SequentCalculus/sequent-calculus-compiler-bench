structure BinomialHeap = struct
  (* Binomial heap (Okasaki, Purely Functional Data Structures, Section 3.2):
     a list of binomial trees in increasing order of rank *)

  datatype tree = Node of int * int * tree list

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun make_list n x =
    if n = 0 then nil
    else
      let val y = lcg x
      in y :: make_list (n - 1) y
      end

  fun rev l acc =
    case l of
         nil => acc
       | t :: ts => rev ts (t :: acc)

  fun rank (Node (r, _, _)) = r

  fun root (Node (_, x, _)) = x

  fun link t1 t2 =
    case (t1, t2) of
         (Node (r, x1, c1), Node (_, x2, c2)) =>
           if x1 <= x2 then Node (r + 1, x1, t2 :: c1)
           else Node (r + 1, x2, t1 :: c2)

  fun ins_tree t ts =
    case ts of
         nil => [t]
       | t2 :: ts2 =>
           if rank t < rank t2 then t :: ts else ins_tree (link t t2) ts2

  fun insert x ts = ins_tree (Node (0, x, nil)) ts

  fun merge ts1 ts2 =
    case (ts1, ts2) of
         (nil, _) => ts2
       | (_, nil) => ts1
       | (t1 :: ts1r, t2 :: ts2r) =>
           if rank t1 < rank t2 then t1 :: merge ts1r ts2
           else if rank t2 < rank t1 then t2 :: merge ts1 ts2r
           else ins_tree (link t1 t2) (merge ts1r ts2r)

  fun remove_min_tree ts =
    case ts of
         nil => (Node (0, ~1, nil), nil)
       | [t] => (t, nil)
       | t :: rest =>
           let val (t2, ts2) = remove_min_tree rest
           in if root t <= root t2 then (t, rest) else (t2, t :: ts2)
           end

  fun find_min ts =
    let val (t, _) = remove_min_tree ts
    in root t
    end

  fun delete_min ts =
    let val (Node (_, _, ts1), ts2) = remove_min_tree ts
    in merge (rev ts1 nil) ts2
    end

  fun build l h =
    case l of
         nil => h
       | x :: xs => build xs (insert x h)

  (* repeatedly remove the minimum, producing the sorted list *)
  fun drain h =
    case h of
         nil => nil
       | _ :: _ => find_min h :: drain (delete_min h)

  fun heap_sort l = drain (build l nil)

  fun checksum l acc =
    case l of
         nil => acc
       | x :: xs => checksum xs (((acc * 31) + x) mod 1000000007)

  fun run_bench n =
    let val l = make_list n 42
    in checksum (heap_sort l) 0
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
