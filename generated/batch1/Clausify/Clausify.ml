type formula =
  | Sym of int
  | Not of formula
  | Dis of formula * formula
  | Con of formula * formula
  | Imp of formula * formula
  | Eqv of formula * formula

type clause = Clause of int list * int list

(* eliminate connectives other than not, disjunction and conjunction *)
let rec elim f =
  match f with
    | Sym s -> Sym s
    | Not p -> Not (elim p)
    | Dis (p, q) -> Dis (elim p, elim q)
    | Con (p, q) -> Con (elim p, elim q)
    | Imp (p, q) -> Dis (Not (elim p), elim q)
    | Eqv (p, q) -> Con (elim (Imp (p, q)), elim (Imp (q, p)))

(* shift negation to innermost positions *)
let rec negin f =
  match f with
    | Not (Not p) -> negin p
    | Not (Dis (p, q)) -> Con (negin (Not p), negin (Not q))
    | Not (Con (p, q)) -> Dis (negin (Not p), negin (Not q))
    | Dis (p, q) -> Dis (negin p, negin q)
    | Con (p, q) -> Con (negin p, negin q)
    | _ -> f

let conjunct f =
  match f with
    | Con _ -> true
    | _ -> false

(* shift disjunction within conjunction *)
let rec disin f =
  match f with
    | Dis (p, Con (q, r)) -> Con (disin (Dis (p, q)), disin (Dis (p, r)))
    | Dis (Con (p, q), r) -> Con (disin (Dis (p, r)), disin (Dis (q, r)))
    | Dis (p, q) ->
        let dp = disin p in
        let dq = disin q in
        if conjunct dp || conjunct dq then disin (Dis (dp, dq))
        else Dis (dp, dq)
    | Con (p, q) -> Con (disin p, disin q)
    | _ -> f

(* split conjunctive proposition into a list of conjuncts *)
let rec split f a =
  match f with
    | Con (p, q) -> split p (split q a)
    | _ -> f :: a

(* insertion of an item into an ordered list *)
let rec insert (x : int) l =
  match l with
    | [] -> [x]
    | y :: ys ->
        if x < y then x :: l
        else if y < x then y :: insert x ys
        else l

(* separate positive and negative literals, eliminating duplicates *)
let rec clause_loop f x =
  match (f, x) with
    | (Dis (p, q), _) -> clause_loop p (clause_loop q x)
    | (Sym s, Clause (c, a)) -> Clause (insert s c, a)
    | (Not (Sym s), Clause (c, a)) -> Clause (c, insert s a)
    | _ -> x

let clause f = clause_loop f (Clause ([], []))

let rec elem (x : int) l =
  match l with
    | [] -> false
    | y :: ys -> if x = y then true else elem x ys

let rec any_elem c a =
  match c with
    | [] -> false
    | x :: xs -> if elem x a then true else any_elem xs a

(* remove clauses that are tautologies *)
let tautclause cl =
  match cl with
    | Clause (c, a) -> any_elem c a

(* lexicographic comparison of literal lists: -1, 0 or 1 *)
let rec compare_list (l1 : int list) (l2 : int list) =
  match (l1, l2) with
    | ([], []) -> 0
    | ([], _ :: _) -> -1
    | (_ :: _, []) -> 1
    | (x :: xs, y :: ys) ->
        if x < y then -1
        else if y < x then 1
        else compare_list xs ys

let compare_clause cl1 cl2 =
  match (cl1, cl2) with
    | (Clause (c1, a1), Clause (c2, a2)) ->
        let r = compare_list c1 c2 in
        if r = 0 then compare_list a1 a2 else r

let rec insert_clause x l =
  match l with
    | [] -> [x]
    | y :: ys ->
        let r = compare_clause x y in
        if r < 0 then x :: l
        else if r > 0 then y :: insert_clause x ys
        else l

(* form unique clausal axioms excluding tautologies *)
let rec unicl a =
  match a with
    | [] -> []
    | p :: ps ->
        let x = unicl ps in
        let cp = clause p in
        if tautclause cp then x else insert_clause cp x

let clauses f = unicl (split (disin (negin (elim f))) [])

let rec sum_list l =
  match l with
    | [] -> 0
    | x :: xs -> x + sum_list xs

(* number of clauses plus the sum of all their literals *)
let rec check cs =
  match cs with
    | [] -> 0
    | Clause (c, a) :: rest -> 1 + sum_list c + sum_list a + check rest

(* (a = a = a) as parsed by NoFib's clausify: a = (a = a) *)
let eqv3 v = Eqv (Sym v, Eqv (Sym v, Sym v))

(* (a = a = a) = (a = a = a) = (a = a = a) *)
let formula v = Eqv (eqv3 v, Eqv (eqv3 v, eqv3 v))

let rec loop i acc =
  if i = 0 then acc
  else loop (i - 1) (acc + check (clauses (formula i)))

let rec main_loop iters n =
  let res = loop n 0 in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
