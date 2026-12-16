structure Interp = struct
  (* A small lambda calculus with integers; variables are de Bruijn indices.
     Fix body is the recursive function `fix self. \x. body`: inside body, Var 0 is the
     argument x and Var 1 is the function itself. *)
  datatype expr =
      Lit of int
    | Var of int
    | Lam of expr
    | App of expr * expr
    | Add of expr * expr
    | Sub of expr * expr
    | IfZero of expr * expr * expr
    | Fix of expr

  (* Values; closures pair a body with its environment, a list of values. *)
  datatype value = IntV of int | Clo of expr * value list | FixClo of expr * value list

  fun nth env i =
    case env of
         nil => IntV 0
       | v :: vs => if i = 0 then v else nth vs (i - 1)

  fun as_int v =
    case v of
         IntV n => n
       | Clo _ => 0
       | FixClo _ => 0

  fun eval e env =
    case e of
         Lit n => IntV n
       | Var i => nth env i
       | Lam body => Clo (body, env)
       | App (f, a) => apply (eval f env) (eval a env)
       | Add (a, b) => IntV (as_int (eval a env) + as_int (eval b env))
       | Sub (a, b) => IntV (as_int (eval a env) - as_int (eval b env))
       | IfZero (c, t, el) =>
           if as_int (eval c env) = 0 then eval t env else eval el env
       | Fix body => FixClo (body, env)

  and apply f v =
    case f of
         IntV _ => IntV 0
       | Clo (body, env) => eval body (v :: env)
       | FixClo (body, env) => eval body (v :: f :: env)

  (* fix fib. \x. if x == 0 then 0 else if x - 1 == 0 then 1 else fib (x - 1) + fib (x - 2) *)
  fun fib () =
    Fix
      (IfZero (Var 0,
        Lit 0,
        IfZero (Sub (Var 0, Lit 1),
          Lit 1,
          Add (App (Var 1, Sub (Var 0, Lit 1)), App (Var 1, Sub (Var 0, Lit 2))))))

  (* (\fib. fib n) fib *)
  fun program n = App (Lam (App (Var 0, Lit n)), fib ())

  fun main_loop iters n =
    let val res = as_int (eval (program n) nil)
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
