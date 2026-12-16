structure CFold = struct
  datatype expr = Var of int | Val of int | Add of expr * expr | Mul of expr * expr

  fun mk_expr n v =
    if n = 0 then (if v = 0 then Var 1 else Val v)
    else Add (mk_expr (n - 1) (v + 1), mk_expr (n - 1) (Int.max (v - 1, 0)))

  fun append_add e0 e3 =
    case e0 of
         Add (e1, e2) => Add (e1, append_add e2 e3)
       | _ => Add (e0, e3)

  fun append_mul e0 e3 =
    case e0 of
         Mul (e1, e2) => Mul (e1, append_mul e2 e3)
       | _ => Mul (e0, e3)

  fun reassoc e =
    case e of
         Add (e1, e2) => append_add (reassoc e1) (reassoc e2)
       | Mul (e1, e2) => append_mul (reassoc e1) (reassoc e2)
       | _ => e

  fun cfold e =
    case e of
         Add (e1, e2) =>
           let val e1' = cfold e1
               val e2' = cfold e2
           in
             case (e1', e2') of
                  (Val a, Val b) => Val (a + b)
                | (Val a, Add (Val b, f)) => Add (Val (a + b), f)
                | (Val a, Add (f, Val b)) => Add (Val (a + b), f)
                | _ => Add (e1', e2')
           end
       | Mul (e1, e2) =>
           let val e1' = cfold e1
               val e2' = cfold e2
           in
             case (e1', e2') of
                  (Val a, Val b) => Val (a * b)
                | (Val a, Mul (Val b, f)) => Mul (Val (a * b), f)
                | (Val a, Mul (f, Val b)) => Mul (Val (a * b), f)
                | _ => Mul (e1', e2')
           end
       | _ => e

  fun eval e =
    case e of
         Var _ => 0
       | Val v => v
       | Add (e1, e2) => eval e1 + eval e2
       | Mul (e1, e2) => eval e1 * eval e2

  fun run_bench n =
    let val e = mk_expr n 1
    in eval (cfold (reassoc e))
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
