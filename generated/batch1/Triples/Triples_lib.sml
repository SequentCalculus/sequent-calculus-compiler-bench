structure Triples = struct
  (* Backtracking with two continuations: the success continuation receives the chosen value and
     the failure continuation, which resumes the search with the remaining choices. Results of all
     successful branches are summed modulo 1000000007. *)
  type fk = unit -> int
  type sk = int -> fk -> int

  (* Nondeterministically choose a number from n down to 1. *)
  fun choice n (sk : sk) (fk : fk) =
    if n < 1 then fk ()
    else sk n (fn () => choice (n - 1) sk fk)

  fun hash i j k = ((53 * i) + (2809 * j) + (148877 * k)) mod 1000000007

  fun triple n s (fk : fk) =
    choice n (fn i => fn fk1 =>
      choice (i - 1) (fn j => fn fk2 =>
        choice (j - 1) (fn k => fn fk3 =>
          if i + j + k = s then (hash i j k + fk3 ()) mod 1000000007
          else fk3 ()) fk2) fk1) fk

  fun run_bench n s = triple n s (fn () => 0)

  fun main_loop iters n s =
    let val res = run_bench n s
    in
      if iters = 1 then
        print ((Int.toString res) ^ "\n")
      else main_loop (iters - 1) n s
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val n = valOf (Int.fromString (hd (tl args)))
        val s = valOf (Int.fromString (hd (tl (tl args))))
    in
      main_loop iters n s
    end
end
