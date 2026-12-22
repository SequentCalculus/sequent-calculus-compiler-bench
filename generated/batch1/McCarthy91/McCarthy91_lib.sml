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

  fun run args =
    let val n = valOf (Int.fromString (hd args))
        val res = run_bench n
    in
      print ((Int.toString res) ^ "\n")
    end
end
