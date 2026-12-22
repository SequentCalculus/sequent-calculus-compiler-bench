structure Hofstadter = struct
  (* Hofstadter Female and Male sequences by naive mutual recursion.
     The result is the sum over i in [0, n] of f(i) + m(i). *)
  fun f n =
    if n = 0 then 1
    else n - m (f (n - 1))

  and m n =
    if n = 0 then 0
    else n - f (m (n - 1))

  fun sum_loop i n acc =
    if n < i then acc
    else sum_loop (i + 1) n (acc + (f i + m i))

  fun run_bench n = sum_loop 0 n 0

  fun run args =
    let val n = valOf (Int.fromString (hd args))
        val res = run_bench n
    in
      print ((Int.toString res) ^ "\n")
    end
end
