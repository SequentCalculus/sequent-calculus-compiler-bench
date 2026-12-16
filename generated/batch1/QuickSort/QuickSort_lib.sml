structure QuickSort = struct
  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun make_list n x =
    if n = 0 then nil
    else
      let val y = lcg x
      in y :: make_list (n - 1) y
      end

  fun partition p l lo hi =
    case l of
         nil => (lo, hi)
       | x :: xs =>
           if x < p then partition p xs (x :: lo) hi
           else partition p xs lo (x :: hi)

  fun append_list l1 l2 =
    case l1 of
         nil => l2
       | x :: xs => x :: append_list xs l2

  fun quick_sort l =
    case l of
         nil => nil
       | p :: xs =>
           let val (lo, hi) = partition p xs nil nil
           in append_list (quick_sort lo) (p :: quick_sort hi)
           end

  fun checksum l acc =
    case l of
         nil => acc
       | x :: xs => checksum xs (((acc * 31) + x) mod 1000000007)

  fun run_bench n =
    let val l = make_list n 42
    in checksum (quick_sort l) 0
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
