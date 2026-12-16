structure RandomAccessList = struct
  datatype tree = Leaf of int | Node of int * tree * tree

  datatype rlist = RNil | RCons of int * tree * rlist

  fun ral_cons x ts =
    case ts of
         RCons (w1, t1, RCons (w2, t2, rest2)) =>
           if w1 = w2 then RCons (1 + w1 + w2, Node (x, t1, t2), rest2)
           else RCons (1, Leaf x, ts)
       | _ => RCons (1, Leaf x, ts)

  fun tree_lookup w i t =
    case t of
         Leaf x => if i = 0 then x else 0
       | Node (x, t1, t2) =>
           if i = 0 then x
           else
             let val h = w div 2
             in
               if i <= h then tree_lookup h (i - 1) t1
               else tree_lookup h (i - 1 - h) t2
             end

  fun tree_update w i y t =
    case t of
         Leaf _ => if i = 0 then Leaf y else t
       | Node (x, t1, t2) =>
           if i = 0 then Node (y, t1, t2)
           else
             let val h = w div 2
             in
               if i <= h then Node (x, tree_update h (i - 1) y t1, t2)
               else Node (x, t1, tree_update h (i - 1 - h) y t2)
             end

  fun ral_lookup i ts =
    case ts of
         RNil => 0
       | RCons (w, t, rest) =>
           if i < w then tree_lookup w i t else ral_lookup (i - w) rest

  fun ral_update i y ts =
    case ts of
         RNil => RNil
       | RCons (w, t, rest) =>
           if i < w then RCons (w, tree_update w i y t, rest)
           else RCons (w, t, ral_update (i - w) y rest)

  fun build i n ts =
    if i = n then ts else build (i + 1) n (ral_cons i ts)

  fun update_all i n ts =
    if i = n then ts
    else
      let val y = ((ral_lookup i ts * 2) + i) mod 1000000007
      in update_all (i + 1) n (ral_update i y ts)
      end

  fun sum_all i n ts acc =
    if i = n then acc
    else sum_all (i + 1) n ts ((acc + ral_lookup i ts) mod 1000000007)

  fun run_bench n =
    let val ts = build 0 n RNil
        val ts2 = update_all 0 n ts
    in sum_all 0 n ts2 0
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
