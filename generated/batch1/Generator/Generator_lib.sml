structure Generator = struct
  datatype tree = Leaf | Node of tree * int * tree

  datatype step = Done | Yield of int * (unit -> step)

  fun make n =
    if n = 0 then Leaf
    else
      let val t = make (n - 1)
      in Node (t, n, t)
      end

  (* CPS traversal: `k` resumes the generator after the subtree `t` is exhausted. *)
  fun iterate t (k : unit -> step) =
    case t of
         Leaf => k ()
       | Node (l, v, r) => iterate l (fn () => Yield (v, fn () => iterate r k))

  fun generate t = iterate t (fn () => Done)

  fun sum a s =
    case s of
         Done => a
       | Yield (v, g) => sum (a + v) (g ())

  fun run_bench n = sum 0 (generate (make n))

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
