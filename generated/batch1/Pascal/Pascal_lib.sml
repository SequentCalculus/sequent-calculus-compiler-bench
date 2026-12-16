structure Pascal = struct
  val modulus = 1000000007

  fun append_zero l =
    case l of
         nil => [0]
       | x :: xs => x :: append_zero xs

  fun zip_add xs ys =
    case (xs, ys) of
         (nil, _) => nil
       | (_, nil) => nil
       | (x :: xs2, y :: ys2) => ((x + y) mod modulus) :: zip_add xs2 ys2

  fun next_row row = zip_add (0 :: row) (append_zero row)

  fun checksum_loop l acc =
    case l of
         nil => acc
       | x :: xs => checksum_loop xs (((acc * 31) + x) mod modulus)

  fun checksum l = checksum_loop l 0

  fun rows_loop i n row acc =
    let val acc2 = (acc + checksum row) mod modulus
    in
      if i = n then acc2
      else rows_loop (i + 1) n (next_row row) acc2
    end

  fun run_bench n = rows_loop 0 n [1] 0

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
