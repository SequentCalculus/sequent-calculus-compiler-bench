structure MergeSort = struct
  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun make_list n x =
    if n = 0 then nil
    else
      let val y = lcg x
      in y :: make_list (n - 1) y
      end

  fun split l a b =
    case l of
         nil => (a, b)
       | x :: xs => split xs b (x :: a)

  fun merge l1 l2 =
    case (l1, l2) of
         (nil, _) => l2
       | (_, nil) => l1
       | (x1 :: xs1, x2 :: xs2) =>
           if x1 <= x2
           then x1 :: (merge xs1 l2)
           else x2 :: (merge l1 xs2)

  fun merge_sort l =
    case l of
         nil => nil
       | [_] => l
       | _ =>
           let val (a, b) = split l nil nil
           in merge (merge_sort a) (merge_sort b)
           end

  fun checksum l acc =
    case l of
         nil => acc
       | x :: xs => checksum xs (((acc * 31) + x) mod 1000000007)

  fun run_bench n =
    let val l = make_list n 42
    in checksum (merge_sort l) 0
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
