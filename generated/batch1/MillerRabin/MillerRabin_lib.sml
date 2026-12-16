structure MillerRabin = struct
  (* Deterministic Miller-Rabin with the bases 2, 3, 5, 7 (correct below 3215031751).
     Counts the primes in [1000000000 - n, 1000000000). All moduli stay below 2^30,
     so every product in powmod and squarings stays below 2^60. *)
  fun powmod b e m =
    if e = 0 then 1
    else
      let val h = powmod ((b * b) mod m) (e div 2) m
      in
        if e mod 2 = 1 then (b * h) mod m else h
      end

  fun odd_part d =
    if d mod 2 = 0 then odd_part (d div 2) else d

  fun two_exponent d =
    if d mod 2 = 0 then 1 + two_exponent (d div 2) else 0

  (* x <> n - 1; square up to s more times looking for n - 1 *)
  fun squarings x s n =
    if s = 0 then false
    else
      let val y = (x * x) mod n
      in
        if y = n - 1 then true else squarings y (s - 1) n
      end

  (* n - 1 = d * 2^s with d odd *)
  fun witness_ok a d s n =
    let val b = a mod n
    in
      if b = 0 then true
      else
        let val x = powmod b d n
        in
          if x = 1 orelse x = n - 1 then true
          else squarings x (s - 1) n
        end
    end

  fun is_prime n =
    if n < 2 then false
    else if n < 4 then true
    else if n mod 2 = 0 then false
    else
      let val d = odd_part (n - 1)
          val s = two_exponent (n - 1)
      in
        witness_ok 2 d s n
        andalso witness_ok 3 d s n
        andalso witness_ok 5 d s n
        andalso witness_ok 7 d s n
      end

  fun count_loop i hi acc =
    if i < hi then
      count_loop (i + 1) hi (if is_prime i then acc + 1 else acc)
    else acc

  fun run_bench n =
    let val hi = 1000000000
    in
      count_loop (hi - n) hi 0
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
