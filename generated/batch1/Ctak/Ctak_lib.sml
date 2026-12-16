structure Ctak = struct
  structure CC = SMLofNJ.Cont

  fun ctak_aux x y z k =
    if y < x then
      CC.callcc (ctak_aux
        (CC.callcc (ctak_aux (x - 1) y z))
        (CC.callcc (ctak_aux (y - 1) z x))
        (CC.callcc (ctak_aux (z - 1) x y)))
    else CC.throw k z

  fun ctak x y z = CC.callcc (ctak_aux x y z)

  fun main_loop iters x y z =
    let val res = ctak x y z
    in
      if iters = 1 then
        print ((Int.toString res) ^ "\n")
      else main_loop (iters - 1) x y z
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val x = valOf (Int.fromString (hd (tl args)))
        val y = valOf (Int.fromString (hd (tl (tl args))))
        val z = valOf (Int.fromString (hd (tl (tl (tl args)))))
    in
      main_loop iters x y z
    end
end
