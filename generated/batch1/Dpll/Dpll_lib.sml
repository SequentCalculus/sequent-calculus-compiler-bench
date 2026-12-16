structure Dpll = struct
  datatype res = Sat of int | Unsat of int

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun has_var c vr =
    case c of
         nil => false
       | l :: ls => if l = vr then true else if l = ~ vr then true else has_var ls vr

  (* A clause of k literals over distinct variables 1..v. *)
  fun gen_clause x v k acc =
    if k = 0 then (acc, x)
    else
      let val x1 = lcg x
          val vr = ((x1 div 65536) mod v) + 1
      in
        if has_var acc vr then gen_clause x1 v k acc
        else
          let val x2 = lcg x1
          in
            if ((x2 div 65536) mod 2) = 0 then gen_clause x2 v (k - 1) (vr :: acc)
            else gen_clause x2 v (k - 1) ((~ vr) :: acc)
          end
      end

  (* A random 3-SAT formula with nc clauses over v variables. *)
  fun gen_formula x v nc acc =
    if nc = 0 then (acc, x)
    else
      let val (c, x2) = gen_clause x v 3 nil
      in gen_formula x2 v (nc - 1) (c :: acc)
      end

  fun contains c l =
    case c of
         nil => false
       | y :: ys => if y = l then true else contains ys l

  fun remove c l =
    case c of
         nil => nil
       | y :: ys => if y = l then remove ys l else y :: remove ys l

  (* Simplify the clause set by setting literal l to true. *)
  fun assign cs l =
    case cs of
         nil => nil
       | c :: rest => if contains c l then assign rest l else remove c (~ l) :: assign rest l

  fun has_empty cs =
    case cs of
         nil => false
       | nil :: _ => true
       | _ :: rest => has_empty rest

  (* The literal of the first unit clause, or 0 if there is none. *)
  fun find_unit cs =
    case cs of
         nil => 0
       | [l] :: _ => l
       | _ :: rest => find_unit rest

  (* DPLL with unit propagation, splitting on the first literal of the first clause;
     d counts the decisions (splits) made so far. *)
  fun dpll cs d =
    case cs of
         nil => Sat d
       | c :: _ =>
           if has_empty cs then Unsat d
           else
             let val u = find_unit cs
             in
               if u = 0 then
                 (case c of
                       nil => Unsat d
                     | l :: _ =>
                         (case dpll (assign cs l) (d + 1) of
                               Sat d1 => Sat d1
                             | Unsat d1 => dpll (assign cs (~ l)) d1))
               else dpll (assign cs u) d
             end

  (* Solve m random instances; returns sat * 1000 + (decisions mod 1000). *)
  fun solve_all i m v nc x sat d =
    if i = m then (sat * 1000) + (d mod 1000)
    else
      let val (cs, x2) = gen_formula x v nc nil
      in
        case dpll cs d of
             Sat d1 => solve_all (i + 1) m v nc x2 (sat + 1) d1
           | Unsat d1 => solve_all (i + 1) m v nc x2 sat d1
      end

  fun run_bench m v = solve_all 0 m v (((426 * v) + 50) div 100) 42 0 0

  fun main_loop iters m v =
    let val res = run_bench m v
    in
      if iters = 1 then
        print ((Int.toString res) ^ "\n")
      else main_loop (iters - 1) m v
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val m = valOf (Int.fromString (hd (tl args)))
        val v = valOf (Int.fromString (hd (tl (tl args))))
    in
      main_loop iters m v
    end
end
