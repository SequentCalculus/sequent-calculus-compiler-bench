structure Hanoi = struct
  datatype move = Move of int * int

  (* Moves for transferring n disks from peg `from` to peg `to`, prepended to `acc`. *)
  fun hanoi n from to_ via acc =
    if n = 0 then acc
    else hanoi (n - 1) from via to_ (Move (from, to_) :: hanoi (n - 1) via to_ from acc)

  fun len_loop l acc =
    case l of
         nil => acc
       | _ :: ms => len_loop ms (acc + 1)

  fun checksum l acc =
    case l of
         nil => acc
       | Move (from, to_) :: ms => checksum ms (((acc * 31) + ((from * 3) + to_)) mod 1000000007)

  fun run_bench n =
    let val moves = hanoi n 1 3 2 nil
    in
      len_loop moves 0 + checksum moves 0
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
