structure Nbe = struct
  (* Untyped lambda terms with de Bruijn indices. *)
  datatype term = Var of int | Lam of term | App of term * term

  (* Semantic values: functions are represented by meta-level functions, stuck terms by
     neutral values whose variables are de Bruijn levels. *)
  datatype value = VLam of (value -> value) | VNeutral of neutral
  and neutral = NVar of int | NApp of neutral * value

  fun nth env i =
    case env of
         nil => VNeutral (NVar ~1)
       | v :: vs => if i = 0 then v else nth vs (i - 1)

  fun eval t env =
    case t of
         Var i => nth env i
       | Lam body => VLam (fn v => eval body (v :: env))
       | App (f, a) => do_app (eval f env) (eval a env)

  and do_app f a =
    case f of
         VLam g => g a
       | VNeutral n => VNeutral (NApp (n, a))

  (* Read a value back to a term in normal form under `depth` binders. *)
  fun readback depth v =
    case v of
         VLam g => Lam (readback (depth + 1) (g (VNeutral (NVar depth))))
       | VNeutral n => readback_neutral depth n

  and readback_neutral depth n =
    case n of
         NVar level => Var (depth - level - 1)
       | NApp (n2, v) => App (readback_neutral depth n2, readback depth v)

  fun normalize t = readback 0 (eval t nil)

  (* f (f (... (f x))) with k applications, where f = Var(1) and x = Var(0). *)
  fun church_body k =
    if k = 0 then Var 0 else App (Var 1, church_body (k - 1))

  (* The Church numeral \f. \x. f^k x. *)
  fun church k = Lam (Lam (church_body k))

  (* add = \m. \n. \f. \x. m f (n f x) *)
  fun add () = Lam (Lam (Lam (Lam (App (App (Var 3, Var 1), App (App (Var 2, Var 1), Var 0))))))

  (* mul = \m. \n. \f. m (n f) *)
  fun mul () = Lam (Lam (Lam (App (Var 2, App (Var 1, Var 0)))))

  (* Number of applications in a term; for a Church numeral in normal form this is its value. *)
  fun count_apps t =
    case t of
         Var _ => 0
       | Lam body => count_apps body
       | App (f, a) => 1 + count_apps f + count_apps a

  (* Normalizes add (mul m n) m, which yields the numeral m * n + m. *)
  fun compute m n =
    let val cm = church m
        val cn = church n
    in count_apps (normalize (App (App (add (), App (App (mul (), cm), cn)), cm)))
    end

  fun loop i n acc =
    if i = 0 then acc
    else loop (i - 1) n (acc + compute i n)

  fun main_loop iters k n =
    let val res = loop k n 0
    in
      if iters = 1 then
        print ((Int.toString res) ^ "\n")
      else main_loop (iters - 1) k n
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val k = valOf (Int.fromString (hd (tl args)))
        val n = valOf (Int.fromString (hd (tl (tl args))))
    in
      main_loop iters k n
    end
end
