structure BinaryTrees = struct
  datatype tree = Leaf | Node of tree * tree

  fun make d =
    if d = 0 then Node (Leaf, Leaf)
    else Node (make (d - 1), make (d - 1))

  fun check t =
    case t of
         Leaf => 0
       | Node (l, r) => 1 + check l + check r

  fun pow2 n = if n = 0 then 1 else 2 * pow2 (n - 1)

  fun loop_iters i d acc =
    if i = 0 then acc
    else loop_iters (i - 1) d (acc + check (make d))

  fun loop_depths d min_depth max_depth acc =
    if max_depth < d then acc
    else
      let val iters = pow2 (max_depth - d + min_depth)
      in loop_depths (d + 2) min_depth max_depth (acc + loop_iters iters d 0)
      end

  fun run_bench n =
    let val min_depth = 4
        val max_depth = Int.max (min_depth + 2, n)
        val stretch = check (make (max_depth + 1))
        val long_lived = make max_depth
        val res = loop_depths min_depth min_depth max_depth 0
    in
      stretch + res + check long_lived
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
