structure Fibc = struct
  structure CC = SMLofNJ.Cont

  fun addc x y k =
    if y = 0 then CC.throw k x
    else addc (x + 1) (y - 1) k

  fun fibc x c =
    if x = 0 then CC.throw c 0
    else if x - 1 = 0 then CC.throw c 1
    else addc (CC.callcc (fibc (x - 1))) (CC.callcc (fibc (x - 2))) c

  fun main_loop iters n =
    let val res = CC.callcc (fibc n)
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
