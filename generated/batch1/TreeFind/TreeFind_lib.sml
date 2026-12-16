structure TreeFind = struct
  structure CC = SMLofNJ.Cont

  datatype tree = Leaf | Node of tree * int * tree

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  (* Complete binary tree of depth d; the node with seed s holds the value
     (s div 65536) mod 10000 and its children get the seeds lcg(s) and lcg(s + 1). *)
  fun make d s =
    if d = 0 then Leaf
    else Node (make (d - 1) (lcg s), (s div 65536) mod 10000, make (d - 1) (lcg (s + 1)))

  (* Depth-first search that throws value + depth to k at the first node
     holding the target; returns 0 if the target is not in the tree. *)
  fun find t target depth k =
    case t of
         Leaf => 0
       | Node (l, v, r) =>
           if v = target then CC.throw k (v + depth)
           else find l target (depth + 1) k + find r target (depth + 1) k

  fun search t target = CC.callcc (find t target 0)

  fun loop q t s acc =
    if q = 0 then acc
    else
      let val s1 = lcg s
      in loop (q - 1) t s1 (acc + search t (s1 mod 1000))
      end

  fun run_bench d m =
    let val t = make d (lcg 42)
    in loop m t 42 0
    end

  fun main_loop iters d m =
    let val res = run_bench d m
    in
      if iters = 1 then
        print ((Int.toString res) ^ "\n")
      else main_loop (iters - 1) d m
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val d = valOf (Int.fromString (hd (tl args)))
        val m = valOf (Int.fromString (hd (tl (tl args))))
    in
      main_loop iters d m
    end
end
