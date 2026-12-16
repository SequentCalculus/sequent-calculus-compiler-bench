structure Zipper = struct
  datatype tree = Leaf | Node of tree * int * tree

  datatype ctx = Top | L of ctx * int * tree | R of tree * int * ctx

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun make d =
    if d = 0 then Leaf
    else Node (make (d - 1), 0, make (d - 1))

  fun sum_tree t =
    case t of
         Leaf => 0
       | Node (l, v, r) => sum_tree l + v + sum_tree r

  fun incr t =
    case t of
         Leaf => Leaf
       | Node (l, v, r) => Node (l, v + 1, r)

  fun zip_up t c =
    case c of
         Top => t
       | L (c1, v, r) => zip_up (Node (t, v, r)) c1
       | R (l, v, c1) => zip_up (Node (l, v, t)) c1

  fun go_up m x t c ups =
    case c of
         Top => walk (m - 1) x (incr t) Top ups
       | L (c1, v, r) => walk (m - 1) x (incr (Node (t, v, r))) c1 (ups + 1)
       | R (l, v, c1) => walk (m - 1) x (incr (Node (l, v, t))) c1 (ups + 1)

  and walk m x t c ups =
    if m = 0 then sum_tree (zip_up t c) + ups
    else
      let val y = lcg x
          val dir = y mod 3
      in
        if dir = 0 then go_up m y t c ups
        else
          case t of
               Leaf => go_up m y t c ups
             | Node (l, v, r) =>
                 if dir = 1 then walk (m - 1) y (incr l) (L (c, v, r)) ups
                 else walk (m - 1) y (incr r) (R (l, v, c)) ups
      end

  fun run_bench d m = walk m 42 (make d) Top 0

  fun main_loop iters d m =
    let val res = run_bench d m
    in
      if iters = 1 then
        print ((Int.toString res) ^ "\n")
      else main_loop (iters - 1) d m
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val d = valOf (Int.fromString (hd (tl args)))
        val m = valOf (Int.fromString (hd (tl (tl args))))
    in
      main_loop iters d m
    end
end
