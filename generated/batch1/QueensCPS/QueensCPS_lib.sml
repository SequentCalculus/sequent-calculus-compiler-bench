structure QueensCPS = struct
  (* The failure continuation resumes the search with the number of solutions found
     so far; the success continuation receives a complete placement, the count and
     the failure continuation to backtrack with. *)
  type failk = int -> int
  type succk = int list -> int -> failk -> int

  (* The queen in row `row` is safe from the queens qs placed in the previous columns,
     the first of which is `dist` columns away. *)
  fun safe row dist qs =
    case qs of
         nil => true
       | q :: rest =>
           if q = row then false
           else if q = row + dist then false
           else if q = row - dist then false
           else safe row (dist + 1) rest

  (* Place queens in columns col..n-1. *)
  fun place col n qs c (sk : succk) (fk : failk) =
    if col = n then sk qs c fk
    else try_rows 1 col n qs c sk fk

  (* Try rows row..n for column col; the failure continuation of each attempt tries the next row. *)
  and try_rows row col n qs c (sk : succk) (fk : failk) =
    if n < row then fk c
    else
      let val fk2 = fn c2 => try_rows (row + 1) col n qs c2 sk fk
      in
        if safe row 1 qs then place (col + 1) n (row :: qs) c sk fk2
        else fk2 c
      end

  (* Adds the number of n-queens solutions to c. *)
  fun queens n c =
    place 0 n nil c (fn _ => fn c2 => fn fk => fk (c2 + 1)) (fn c2 => c2)

  fun loop i n acc =
    if i = 0 then acc
    else loop (i - 1) n (queens n acc)

  fun main_loop iters n m =
    let val res = loop m n 0
    in
      if iters = 1 then
        print ((Int.toString res) ^ "\n")
      else main_loop (iters - 1) n m
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val n = valOf (Int.fromString (hd (tl args)))
        val m = valOf (Int.fromString (hd (tl (tl args))))
    in
      main_loop iters n m
    end
end
