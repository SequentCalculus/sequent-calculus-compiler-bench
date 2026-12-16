structure Knapsack = struct
  datatype item = Item of int * int

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  (* n items with weights 1..100 and values 1..1000, drawn from the LCG starting at `seed`. *)
  fun make_items n seed =
    if n = 0 then nil
    else
      let val x1 = lcg seed
          val x2 = lcg x1
      in
        Item ((x1 mod 100) + 1, (x2 mod 1000) + 1) :: make_items (n - 1) x2
      end

  fun total_weight items acc =
    case items of
         nil => acc
       | Item (w, _) :: rest => total_weight rest (acc + w)

  (* Naive 0/1 knapsack: either skip the first item or (if it fits) take it. *)
  fun best items cap =
    case items of
         nil => 0
       | Item (w, v) :: rest =>
           let val skip = best rest cap
           in
             if w <= cap then Int.max (skip, v + best rest (cap - w))
             else skip
           end

  fun run_bench n =
    let val items = make_items n 42
    in
      best items (total_weight items 0 div 2)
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
