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
