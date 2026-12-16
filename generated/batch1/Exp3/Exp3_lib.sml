structure Exp3 = struct
  datatype nat = Z | S of nat

  fun plus x y =
    case x of
         Z => y
       | S xp => S (plus xp y)

  fun mul x y =
    case y of
         Z => Z
       | S yp => plus (mul x yp) x

  fun exp x y =
    case y of
         Z => S Z
       | S yp => mul x (exp x yp)

  fun from_int i = if i < 1 then Z else S (from_int (i - 1))

  fun to_int n =
    case n of
         Z => 0
       | S m => 1 + to_int m

  fun run_bench n = to_int (exp (from_int 3) (from_int n))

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
