structure TreeSort = struct
  datatype tree = Leaf | Node of tree * int * tree

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun make_list n x =
    if n = 0 then nil
    else
      let val y = lcg x
      in y :: make_list (n - 1) y
      end

  fun insert x t =
    case t of
         Leaf => Node (Leaf, x, Leaf)
       | Node (l, y, r) =>
           if x < y then Node (insert x l, y, r) else Node (l, y, insert x r)

  fun build l t =
    case l of
         nil => t
       | x :: xs => build xs (insert x t)

  fun flatten t acc =
    case t of
         Leaf => acc
       | Node (l, y, r) => flatten l (y :: flatten r acc)

  fun tree_sort l = flatten (build l Leaf) nil

  fun checksum l acc =
    case l of
         nil => acc
       | x :: xs => checksum xs (((acc * 31) + x) mod 1000000007)

  fun run_bench n =
    let val l = make_list n 42
    in checksum (tree_sort l) 0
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
