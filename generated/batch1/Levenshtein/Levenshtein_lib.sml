structure Levenshtein = struct
  (* Edit distance of two sequences of length n over the alphabet 0..3 by the
     classic row-by-row DP; each row is an immutable list built from the previous one.
     Pair p in [0, k) uses the LCG seeds 42 + p and 4242 + p (the symbol drawn from
     state x is (x / 65536) % 4); the result is the sum of the k distances. *)
  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun make_seq n x =
    if n = 0 then nil
    else
      let val y = lcg x
      in
        ((y div 65536) mod 4) :: make_seq (n - 1) y
      end

  fun init_row j n =
    if n < j then nil else j :: init_row (j + 1) n

  fun min a b = if a < b then a else b

  fun cost a b = if a = b then 0 else 1

  (* diag = prev[j - 1], ups = prev[j..], left = cur[j - 1] *)
  fun row_loop a bs diag ups left =
    case bs of
         nil => nil
       | b :: bs2 =>
           (case ups of
                 nil => nil
               | up :: ups2 =>
                   let val c = min (min (up + 1) (left + 1)) (diag + cost a b)
                   in
                     c :: row_loop a bs2 up ups2 c
                   end)

  fun next_row a bs prev i =
    case prev of
         nil => nil
       | p0 :: ps => i :: row_loop a bs p0 ps i

  fun last l =
    case l of
         nil => ~1
       | [x] => x
       | _ :: xs => last xs

  fun rows as_ bs prev i =
    case as_ of
         nil => last prev
       | a :: as2 => rows as2 bs (next_row a bs prev i) (i + 1)

  fun distance as_ bs n = rows as_ bs (init_row 0 n) 1

  fun pairs_loop p k n acc =
    if p < k then
      let val as_ = make_seq n (42 + p)
          val bs = make_seq n (4242 + p)
      in
        pairs_loop (p + 1) k n (acc + distance as_ bs n)
      end
    else acc

  fun run_bench n k = pairs_loop 0 k n 0

  fun main_loop iters n k =
    let val res = run_bench n k
    in
      if iters = 1 then
        print ((Int.toString res) ^ "\n")
      else main_loop (iters - 1) n k
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val n = valOf (Int.fromString (hd (tl args)))
        val k = valOf (Int.fromString (hd (tl (tl args))))
    in
      main_loop iters n k
    end
end
