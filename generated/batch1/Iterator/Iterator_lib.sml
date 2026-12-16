structure Iterator = struct
  type consumer = int -> int -> int

  fun range l u (c : consumer) acc =
    if l > u then acc
    else range (l + 1) u c (c l acc)

  fun run_bench n = range 0 n (fn x => fn acc => acc + x) 0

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
