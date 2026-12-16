structure Streams = struct
  (* Infinite streams; they are not memoized, so every uncons recomputes its result. *)
  datatype cell = SCons of int * (unit -> cell)

  fun nats i = fn () => SCons (i, nats (i + 1))

  fun map_stream f s =
    fn () => case s () of SCons (x, rest) => SCons (f x, map_stream f rest)

  fun filter_cell p (SCons (x, rest)) =
        if p x then SCons (x, filter_stream p rest) else filter_cell p (rest ())
  and filter_stream p s = fn () => filter_cell p (s ())

  fun zip_with f s1 s2 =
    fn () =>
      case s1 () of
        SCons (x, rest1) =>
          case s2 () of
            SCons (y, rest2) => SCons (f x y, zip_with f rest1 rest2)

  (* Sum of the first n elements of s, modulo 1000000007. *)
  fun sum_take n s acc =
    if n = 0 then acc
    else
      case s () of
        SCons (x, rest) => sum_take (n - 1) rest ((acc + x) mod 1000000007)

  fun run_bench n =
    let val s1 = map_stream (fn x => (x * x) mod 1000) (nats 0)
        val s2 = filter_stream (fn x => x mod 3 <> 0) (nats 0)
        val s3 = zip_with (fn x => fn y => x + y) s1 s2
    in
      sum_take n s3 0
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
