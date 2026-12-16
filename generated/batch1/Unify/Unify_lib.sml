(* First-order Robinson unification with occurs check, see Unify.sc *)
structure Unify = struct
  datatype term = V of int | F of int * term list

  val num_vars = 6

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun gen_term d off s =
    let val s1 = lcg s
        val h = s1 div 65536
    in
      if d = 0 orelse h mod 4 = 0 then gen_leaf off h s1
      else
        let val (ts, s2) = gen_args (1 + ((h div 4) mod 3)) (d - 1) off s1
        in (F ((h div 12) mod 4, ts), s2) end
    end

  and gen_leaf off h s =
    if (h div 4) mod 2 = 0 then (V (off + ((h div 8) mod num_vars)), s)
    else (F (4 + ((h div 8) mod 3), nil), s)

  and gen_args n d off s =
    if n = 0 then (nil, s)
    else
      let val (t, s1) = gen_term d off s
          val (ts, s2) = gen_args (n - 1) d off s1
      in (t :: ts, s2) end

  fun gen_subst v s =
    if v = num_vars then (nil, s)
    else
      let val s1 = lcg s
          val h = s1 div 65536
      in
        if h mod 3 = 0 then gen_subst (v + 1) s1
        else
          let val (t, s2) = gen_term 2 num_vars s1
              val (rest, s3) = gen_subst (v + 1) s2
          in ((v, t) :: rest, s3) end
      end

  fun apply_subst s t =
    case t of
         V x => lookup_apply s x t
       | F (f, args) => F (f, apply_list s args)

  and lookup_apply s x t =
    case s of
         nil => t
       | (y, u) :: rest => if x = y then u else lookup_apply rest x t

  and apply_list s ts =
    case ts of
         nil => nil
       | t :: rest => apply_subst s t :: apply_list s rest

  fun walk s t =
    case t of
         V x => walk_var s s x t
       | F _ => t

  and walk_var s cur x t =
    case cur of
         nil => t
       | (y, u) :: rest => if x = y then walk s u else walk_var s rest x t

  fun occurs s x t =
    case walk s t of
         V y => x = y
       | F (_, args) => occurs_list s x args

  and occurs_list s x ts =
    case ts of
         nil => false
       | t :: rest => if occurs s x t then true else occurs_list s x rest

  fun bind_var s x t = if occurs s x t then NONE else SOME ((x, t) :: s)

  fun unify s a b =
    let val wa = walk s a
        val wb = walk s b
    in
      case wa of
           V x =>
             (case wb of
                   V y => if x = y then SOME s else SOME ((x, wb) :: s)
                 | F _ => bind_var s x wb)
         | F (f, as') =>
             (case wb of
                   V y => bind_var s y wa
                 | F (g, bs) => if f = g then unify_list s as' bs else NONE)
    end

  and unify_list s as' bs =
    case as' of
         nil => (case bs of nil => SOME s | _ :: _ => NONE)
       | a :: arest =>
           (case bs of
                 nil => NONE
               | b :: brest =>
                   (case unify s a b of
                         NONE => NONE
                       | SOME s1 => unify_list s1 arest brest))

  fun resolve s t =
    case walk s t of
         V x => V x
       | F (f, args) => F (f, resolve_list s args)

  and resolve_list s ts =
    case ts of
         nil => nil
       | t :: rest => resolve s t :: resolve_list s rest

  fun size t =
    case t of
         V _ => 1
       | F (_, args) => 1 + size_list args

  and size_list ts =
    case ts of
         nil => 0
       | t :: rest => size t + size_list rest

  fun make_pair k d s =
    let val (t1, s1) = gen_term d 0 s
    in
      if k mod 4 = 3 then
        let val (t2, s2) = gen_term d 0 s1 in (t1, t2, s2) end
      else
        let val (sigma, s2) = gen_subst 0 s1
        in
          if k mod 4 = 0 then (t1, apply_subst sigma t1, s2)
          else if k mod 4 = 1 then (apply_subst sigma t1, t1, s2)
          else
            let val c = k mod num_vars
                val cyclic = (c, F (0, [V c])) :: sigma
            in (t1, apply_subst cyclic t1, s2) end
        end
    end

  fun run_loop k m d s succ total =
    if k = m then (succ * 1000) + (total mod 1000)
    else
      let val (a, b, s1) = make_pair k d s
      in
        case unify nil a b of
             NONE => run_loop (k + 1) m d s1 succ total
           | SOME mgu =>
               run_loop (k + 1) m d s1 (succ + 1)
                 ((total + size (resolve mgu a)) mod 1000000007)
      end

  fun run_bench m d = run_loop 0 m d 42 0 0

  fun main_loop iters m d =
    let val res = run_bench m d
    in
      if iters = 1 then print (Int.toString res ^ "\n")
      else main_loop (iters - 1) m d
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val m = valOf (Int.fromString (hd (tl args)))
        val d = valOf (Int.fromString (hd (tl (tl args))))
    in
      main_loop iters m d
    end
end
