structure ProductEarly = struct
  structure CC = SMLofNJ.Cont

  fun enumerate i =
    if i < 0 then nil else i :: enumerate (i - 1)

  fun product xs i k =
    case xs of
         nil => 0
       | y :: ys => if y = 0 then CC.throw k i else y * product ys i k

  fun run_product xs i = CC.callcc (product xs i)

  fun loop i xs acc =
    if i = 0 then acc
    else loop (i - 1) xs (acc + run_product xs i)

  fun run_bench n =
    let val xs = enumerate 1000
    in loop n xs 0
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
