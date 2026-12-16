structure StateMonad = struct
  datatype pair = P of int * int

  (* A state monad over an int state. *)
  type state = int -> pair
  type kont = int -> state

  fun ret v : state = fn s => P (v, s)

  fun bind (m : state) (f : kont) : state =
    fn s => case m s of P (v, s2) => f v s2

  fun get () : state = fn s => P (s, s)

  fun put x : state = fn _ => P (0, x)

  (* for i = 1..n: get s; put ((s * 31) + i) mod 1000000007 *)
  fun loop i n : state =
    if i > n then ret 0
    else
      bind (get ()) (fn s =>
        bind (put (((s * 31) + i) mod 1000000007)) (fn _ => loop (i + 1) n))

  fun run_loop n = case loop 1 n 0 of P (_, s) => s

  fun main_loop iters n =
    let val res = run_loop n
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
