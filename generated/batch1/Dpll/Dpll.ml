type res = Sat of int | Unsat of int

let lcg x = ((x * 1103515245) + 12345) mod 2147483648

let rec has_var c vr =
  match c with
    | [] -> false
    | l :: ls -> if l = vr then true else if l = - vr then true else has_var ls vr

(* A clause of k literals over distinct variables 1..v. *)
let rec gen_clause x v k acc =
  if k = 0 then (acc, x)
  else
    let x1 = lcg x in
    let vr = ((x1 / 65536) mod v) + 1 in
    if has_var acc vr then gen_clause x1 v k acc
    else
      let x2 = lcg x1 in
      if ((x2 / 65536) mod 2) = 0 then gen_clause x2 v (k - 1) (vr :: acc)
      else gen_clause x2 v (k - 1) ((- vr) :: acc)

(* A random 3-SAT formula with nc clauses over v variables. *)
let rec gen_formula x v nc acc =
  if nc = 0 then (acc, x)
  else
    let (c, x2) = gen_clause x v 3 [] in
    gen_formula x2 v (nc - 1) (c :: acc)

let rec contains c l =
  match c with
    | [] -> false
    | y :: ys -> if y = l then true else contains ys l

let rec remove c l =
  match c with
    | [] -> []
    | y :: ys -> if y = l then remove ys l else y :: remove ys l

(* Simplify the clause set by setting literal l to true. *)
let rec assign cs l =
  match cs with
    | [] -> []
    | c :: rest -> if contains c l then assign rest l else remove c (- l) :: assign rest l

let rec has_empty cs =
  match cs with
    | [] -> false
    | [] :: _ -> true
    | _ :: rest -> has_empty rest

(* The literal of the first unit clause, or 0 if there is none. *)
let rec find_unit cs =
  match cs with
    | [] -> 0
    | [l] :: _ -> l
    | _ :: rest -> find_unit rest

(* DPLL with unit propagation, splitting on the first literal of the first clause;
   d counts the decisions (splits) made so far. *)
let rec dpll cs d =
  match cs with
    | [] -> Sat d
    | c :: _ ->
        if has_empty cs then Unsat d
        else
          let u = find_unit cs in
          if u = 0 then
            match c with
              | [] -> Unsat d
              | l :: _ ->
                  (match dpll (assign cs l) (d + 1) with
                    | Sat d1 -> Sat d1
                    | Unsat d1 -> dpll (assign cs (- l)) d1)
          else dpll (assign cs u) d

(* Solve m random instances; returns sat * 1000 + (decisions mod 1000). *)
let rec solve_all i m v nc x sat d =
  if i = m then (sat * 1000) + (d mod 1000)
  else
    let (cs, x2) = gen_formula x v nc [] in
    match dpll cs d with
      | Sat d1 -> solve_all (i + 1) m v nc x2 (sat + 1) d1
      | Unsat d1 -> solve_all (i + 1) m v nc x2 sat d1

let run m v = solve_all 0 m v (((426 * v) + 50) / 100) 42 0 0

let rec main_loop iters m v =
  let res = run m v in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) m v

let main =
  let iters = int_of_string Sys.argv.(1) in
  let m = int_of_string Sys.argv.(2) in
  let v = int_of_string Sys.argv.(3) in
  main_loop iters m v
