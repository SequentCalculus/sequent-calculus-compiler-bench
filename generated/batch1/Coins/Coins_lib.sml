structure Coins = struct
  fun coins () = [(250, 55), (100, 88), (25, 88), (10, 99), (5, 122), (1, 177)]

  fun pay v cs =
    if v = 0 then 1
    else
      case cs of
           nil => 0
         | (c, q) :: rest =>
             if v < c then pay v rest
             else
               let val left =
                     if q = 1 then pay (v - c) rest
                     else pay (v - c) ((c, q - 1) :: rest)
               in left + pay v rest
               end

  fun run_bench v = pay v (coins ())

  fun run args =
    let val v = valOf (Int.fromString (hd args))
        val res = run_bench v
    in
      print ((Int.toString res) ^ "\n")
    end
end
