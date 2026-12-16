structure RBTreeCK = struct
  datatype color = Red | Black

  datatype tree = Leaf | Node of color * tree * int * bool * tree

  fun is_red t =
    case t of
         Node (Red, _, _, _, _) => true
       | _ => false

  fun balance_left l k v r =
    case l of
         Node (_, Node (Red, lx, kx, vx, rx), ky, vy, ry) =>
           Node (Red, Node (Black, lx, kx, vx, rx), ky, vy, Node (Black, ry, k, v, r))
       | Node (_, ly, ky, vy, Node (Red, lx, kx, vx, rx)) =>
           Node (Red, Node (Black, ly, ky, vy, lx), kx, vx, Node (Black, rx, k, v, r))
       | Node (_, lx, kx, vx, rx) =>
           Node (Black, Node (Red, lx, kx, vx, rx), k, v, r)
       | Leaf => Leaf

  fun balance_right l k v r =
    case r of
         Node (_, Node (Red, lx, kx, vx, rx), ky, vy, ry) =>
           Node (Red, Node (Black, l, k, v, lx), kx, vx, Node (Black, rx, ky, vy, ry))
       | Node (_, lx, kx, vx, Node (Red, ly, ky, vy, ry)) =>
           Node (Red, Node (Black, l, k, v, lx), kx, vx, Node (Black, ly, ky, vy, ry))
       | Node (_, lx, kx, vx, rx) =>
           Node (Black, l, k, v, Node (Red, lx, kx, vx, rx))
       | Leaf => Leaf

  fun ins t k v =
    case t of
         Leaf => Node (Red, Leaf, k, v, Leaf)
       | Node (Red, l, kx, vx, r) =>
           if k < kx then Node (Red, ins l k v, kx, vx, r)
           else if k > kx then Node (Red, l, kx, vx, ins r k v)
           else Node (Red, l, k, v, r)
       | Node (Black, l, kx, vx, r) =>
           if k < kx then
             (if is_red l then balance_left (ins l k v) kx vx r
              else Node (Black, ins l k v, kx, vx, r))
           else if k > kx then
             (if is_red r then balance_right l kx vx (ins r k v)
              else Node (Black, l, kx, vx, ins r k v))
           else Node (Black, l, k, v, r)

  fun set_black t =
    case t of
         Node (_, l, k, v, r) => Node (Black, l, k, v, r)
       | Leaf => t

  fun insert t k v = set_black (ins t k v)

  fun count t acc =
    case t of
         Leaf => acc
       | Node (_, l, _, v, r) =>
           if v then count r (count l acc + 1) else count r (count l acc)

  fun make_tree_aux n t acc =
    if n <= 0 then t :: acc
    else
      let val n1 = n - 1
          val t1 = insert t n1 (n1 mod 10 = 0)
      in
        if n1 mod 5 = 0 then make_tree_aux n1 t1 (t1 :: acc)
        else make_tree_aux n1 t1 acc
      end

  fun make_tree n = make_tree_aux n Leaf nil

  fun length_trees l acc =
    case l of
         nil => acc
       | _ :: ts => length_trees ts (acc + 1)

  fun count_head l =
    case l of
         nil => 0
       | t :: _ => count t 0

  fun run_bench n =
    case make_tree n of
         nil => 0
       | t :: saved => count t 0 + (length_trees saved 0 + count_head saved)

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
