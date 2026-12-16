structure McCarthy91 = struct
  (* The sum over i in [0, n) of mc91(i % 200): half of the arguments take the
     nested recursion (i % 200 <= 100), the other half return immediately. *)
  fun mc91 n =
    if n > 100 then n - 10
    else mc91 (mc91 (n + 11))

  fun sum_loop i n acc =
    if i < n then sum_loop (i + 1) n (acc + mc91 (i mod 200))
    else acc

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
