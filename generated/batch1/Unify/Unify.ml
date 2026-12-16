(* First-order Robinson unification with occurs check, see Unify.sc *)
type term = V of int | F of int * term list

let num_vars = 6

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec gen_term d off s =
  let s1 = lcg s in
  let h = s1 / 65536 in
  if d = 0 || h mod 4 = 0 then gen_leaf off h s1
  else
    let (ts, s2) = gen_args (1 + ((h / 4) mod 3)) (d - 1) off s1 in
    (F ((h / 12) mod 4, ts), s2)

and gen_leaf off h s =
  if (h / 4) mod 2 = 0 then (V (off + ((h / 8) mod num_vars)), s)
  else (F (4 + ((h / 8) mod 3), []), s)

and gen_args n d off s =
  if n = 0 then ([], s)
  else
    let (t, s1) = gen_term d off s in
    let (ts, s2) = gen_args (n - 1) d off s1 in
    (t :: ts, s2)

let rec gen_subst v s =
  if v = num_vars then ([], s)
  else
    let s1 = lcg s in
    let h = s1 / 65536 in
    if h mod 3 = 0 then gen_subst (v + 1) s1
    else
      let (t, s2) = gen_term 2 num_vars s1 in
      let (rest, s3) = gen_subst (v + 1) s2 in
      ((v, t) :: rest, s3)

let rec apply_subst s t =
  match t with
  | V x -> lookup_apply s x t
  | F (f, args) -> F (f, apply_list s args)

and lookup_apply s x t =
  match s with
  | [] -> t
  | (y, u) :: rest -> if x = y then u else lookup_apply rest x t

and apply_list s ts =
  match ts with
  | [] -> []
  | t :: rest -> apply_subst s t :: apply_list s rest

let rec walk s t =
  match t with
  | V x -> walk_var s s x t
  | F _ -> t

and walk_var s cur x t =
  match cur with
  | [] -> t
  | (y, u) :: rest -> if x = y then walk s u else walk_var s rest x t

let rec occurs s x t =
  match walk s t with
  | V y -> x = y
  | F (_, args) -> occurs_list s x args

and occurs_list s x ts =
  match ts with
  | [] -> false
  | t :: rest -> if occurs s x t then true else occurs_list s x rest

let bind_var s x t = if occurs s x t then None else Some ((x, t) :: s)

let rec unify s a b =
  let wa = walk s a in
  let wb = walk s b in
  match wa with
  | V x -> (
      match wb with
      | V y -> if x = y then Some s else Some ((x, wb) :: s)
      | F _ -> bind_var s x wb)
  | F (f, as_) -> (
      match wb with
      | V y -> bind_var s y wa
      | F (g, bs) -> if f = g then unify_list s as_ bs else None)

and unify_list s as_ bs =
  match as_ with
  | [] -> ( match bs with [] -> Some s | _ :: _ -> None)
  | a :: arest -> (
      match bs with
      | [] -> None
      | b :: brest -> (
          match unify s a b with
          | None -> None
          | Some s1 -> unify_list s1 arest brest))

let rec resolve s t =
  match walk s t with
  | V x -> V x
  | F (f, args) -> F (f, resolve_list s args)

and resolve_list s ts =
  match ts with
  | [] -> []
  | t :: rest -> resolve s t :: resolve_list s rest

let rec size t =
  match t with
  | V _ -> 1
  | F (_, args) -> 1 + size_list args

and size_list ts =
  match ts with
  | [] -> 0
  | t :: rest -> size t + size_list rest

let make_pair k d s =
  let (t1, s1) = gen_term d 0 s in
  if k mod 4 = 3 then
    let (t2, s2) = gen_term d 0 s1 in
    (t1, t2, s2)
  else
    let (sigma, s2) = gen_subst 0 s1 in
    if k mod 4 = 0 then (t1, apply_subst sigma t1, s2)
    else if k mod 4 = 1 then (apply_subst sigma t1, t1, s2)
    else
      let c = k mod num_vars in
      let cyclic = (c, F (0, [ V c ])) :: sigma in
      (t1, apply_subst cyclic t1, s2)

let rec run_loop k m d s succ total =
  if k = m then (succ * 1000) + (total mod 1000)
  else
    let (a, b, s1) = make_pair k d s in
    match unify [] a b with
    | None -> run_loop (k + 1) m d s1 succ total
    | Some mgu ->
        run_loop (k + 1) m d s1 (succ + 1)
          ((total + size (resolve mgu a)) mod 1000000007)

let run m d = run_loop 0 m d 42 0 0

let rec main_loop iters m d =
  let res = run m d in
  if iters = 1 then print_endline (string_of_int res)
  else main_loop (iters - 1) m d

let main =
  let iters = int_of_string Sys.argv.(1) in
  let m = int_of_string Sys.argv.(2) in
  let d = int_of_string Sys.argv.(3) in
  main_loop iters m d
