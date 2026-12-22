structure Collatz = struct
  (* Chain length counts the terms including n and the final 1 (so len(1) = 1). *)
  fun chain_length n =
    if n = 1 then 1
    else if n mod 2 = 0 then 1 + chain_length (n div 2)
    else 1 + chain_length (3 * n + 1)

  fun search i n best_start best_len =
    if i < n then
      let val len = chain_length i
      in
        if best_len < len then search (i + 1) n i len
        else search (i + 1) n best_start best_len
      end
    else best_start * 1000 + best_len

  fun run_bench n = search 1 n 1 1

  fun run args =
    let val n = valOf (Int.fromString (hd args))
        val res = run_bench n
    in
      print ((Int.toString res) ^ "\n")
    end
end
