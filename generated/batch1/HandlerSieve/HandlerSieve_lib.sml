structure HandlerSieve = struct
  type filter = int -> bool

  (* Each prime i found wraps a new filter around `f` that rejects the multiples of i. *)
  fun primes i n a (f : filter) =
    if i > n then a
    else if f i then
      primes (i + 1) n (a + i) (fn e => if e mod i = 0 then false else f e)
    else primes (i + 1) n a f

  fun run_bench n = primes 2 n 0 (fn _ => true)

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
