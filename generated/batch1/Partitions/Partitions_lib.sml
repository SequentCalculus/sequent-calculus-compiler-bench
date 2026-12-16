structure Partitions = struct
  fun partitions n k =
    if n = 0 then 1
    else if n < 0 then 0
    else if k = 0 then 0
    else partitions (n - k) k + partitions n (k - 1)

  fun main_loop iters n =
    let val res = partitions n n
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
