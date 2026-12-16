(* Untyped lambda terms with de Bruijn indices. *)
type term = Var of int | Lam of term | App of term * term

(* Semantic values: functions are represented by meta-level functions, stuck terms by
   neutral values whose variables are de Bruijn levels. *)
type value = VLam of (value -> value) | VNeutral of neutral
and neutral = NVar of int | NApp of neutral * value

let rec nth env i =
  match env with
    | [] -> VNeutral (NVar (-1))
    | v :: vs -> if i = 0 then v else nth vs (i - 1)

let rec eval t env =
  match t with
    | Var i -> nth env i
    | Lam body -> VLam (fun v -> eval body (v :: env))
    | App (f, a) -> do_app (eval f env) (eval a env)

and do_app f a =
  match f with
    | VLam g -> g a
    | VNeutral n -> VNeutral (NApp (n, a))

(* Read a value back to a term in normal form under `depth` binders. *)
let rec readback depth v =
  match v with
    | VLam g -> Lam (readback (depth + 1) (g (VNeutral (NVar depth))))
    | VNeutral n -> readback_neutral depth n

and readback_neutral depth n =
  match n with
    | NVar level -> Var (depth - level - 1)
    | NApp (n2, v) -> App (readback_neutral depth n2, readback depth v)

let normalize t = readback 0 (eval t [])

(* f (f (... (f x))) with k applications, where f = Var(1) and x = Var(0). *)
let rec church_body k =
  if k = 0 then Var 0 else App (Var 1, church_body (k - 1))

(* The Church numeral \f. \x. f^k x. *)
let church k = Lam (Lam (church_body k))

(* add = \m. \n. \f. \x. m f (n f x) *)
let add () = Lam (Lam (Lam (Lam (App (App (Var 3, Var 1), App (App (Var 2, Var 1), Var 0))))))

(* mul = \m. \n. \f. m (n f) *)
let mul () = Lam (Lam (Lam (App (Var 2, App (Var 1, Var 0)))))

(* Number of applications in a term; for a Church numeral in normal form this is its value. *)
let rec count_apps t =
  match t with
    | Var _ -> 0
    | Lam body -> count_apps body
    | App (f, a) -> 1 + count_apps f + count_apps a

(* Normalizes add (mul m n) m, which yields the numeral m * n + m. *)
let compute m n =
  let cm = church m in
  let cn = church n in
  count_apps (normalize (App (App (add (), App (App (mul (), cm), cn)), cm)))

let rec loop i n acc =
  if i = 0 then acc
  else loop (i - 1) n (acc + compute i n)

let rec main_loop iters k n =
  let res = loop k n 0 in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) k n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let k = int_of_string Sys.argv.(2) in
  let n = int_of_string Sys.argv.(3) in
  main_loop iters k n
