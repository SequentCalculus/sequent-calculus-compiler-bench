structure Partitions = struct
  fun partitions n k =
    if n = 0 then 1
    else if n < 0 then 0
    else if k = 0 then 0
    else partitions (n - k) k + partitions n (k - 1)

  fun run args =
    let val n = valOf (Int.fromString (hd args))
        val res = partitions n n
    in
      print ((Int.toString res) ^ "\n")
    end
end
