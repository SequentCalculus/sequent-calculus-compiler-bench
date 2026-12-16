structure Clausify = struct
  datatype formula =
      Sym of int
    | Not of formula
    | Dis of formula * formula
    | Con of formula * formula
    | Imp of formula * formula
    | Eqv of formula * formula

  datatype clause = Clause of int list * int list

  (* eliminate connectives other than not, disjunction and conjunction *)
  fun elim f =
    case f of
         Sym s => Sym s
       | Not p => Not (elim p)
       | Dis (p, q) => Dis (elim p, elim q)
       | Con (p, q) => Con (elim p, elim q)
       | Imp (p, q) => Dis (Not (elim p), elim q)
       | Eqv (p, q) => Con (elim (Imp (p, q)), elim (Imp (q, p)))

  (* shift negation to innermost positions *)
  fun negin f =
    case f of
         Not (Not p) => negin p
       | Not (Dis (p, q)) => Con (negin (Not p), negin (Not q))
       | Not (Con (p, q)) => Dis (negin (Not p), negin (Not q))
       | Dis (p, q) => Dis (negin p, negin q)
       | Con (p, q) => Con (negin p, negin q)
       | _ => f

  fun conjunct f =
    case f of
         Con _ => true
       | _ => false

  (* shift disjunction within conjunction *)
  fun disin f =
    case f of
         Dis (p, Con (q, r)) => Con (disin (Dis (p, q)), disin (Dis (p, r)))
       | Dis (Con (p, q), r) => Con (disin (Dis (p, r)), disin (Dis (q, r)))
       | Dis (p, q) =>
           let val dp = disin p
               val dq = disin q
           in
             if conjunct dp orelse conjunct dq then disin (Dis (dp, dq))
             else Dis (dp, dq)
           end
       | Con (p, q) => Con (disin p, disin q)
       | _ => f

  (* split conjunctive proposition into a list of conjuncts *)
  fun split f a =
    case f of
         Con (p, q) => split p (split q a)
       | _ => f :: a

  (* insertion of an item into an ordered list *)
  fun insert x l =
    case l of
         nil => [x]
       | y :: ys =>
           if x < y then x :: l
           else if y < x then y :: insert x ys
           else l

  (* separate positive and negative literals, eliminating duplicates *)
  fun clause_loop f x =
    case (f, x) of
         (Dis (p, q), _) => clause_loop p (clause_loop q x)
       | (Sym s, Clause (c, a)) => Clause (insert s c, a)
       | (Not (Sym s), Clause (c, a)) => Clause (c, insert s a)
       | _ => x

  fun clause f = clause_loop f (Clause (nil, nil))

  fun elem x l =
    case l of
         nil => false
       | y :: ys => if x = y then true else elem x ys

  fun any_elem c a =
    case c of
         nil => false
       | x :: xs => if elem x a then true else any_elem xs a

  (* remove clauses that are tautologies *)
  fun tautclause (Clause (c, a)) = any_elem c a

  (* lexicographic comparison of literal lists: ~1, 0 or 1 *)
  fun compare_list l1 l2 =
    case (l1, l2) of
         (nil, nil) => 0
       | (nil, _ :: _) => ~1
       | (_ :: _, nil) => 1
       | (x :: xs, y :: ys) =>
           if x < y then ~1
           else if y < x then 1
           else compare_list xs ys

  fun compare_clause (Clause (c1, a1)) (Clause (c2, a2)) =
    let val r = compare_list c1 c2
    in if r = 0 then compare_list a1 a2 else r
    end

  fun insert_clause x l =
    case l of
         nil => [x]
       | y :: ys =>
           let val r = compare_clause x y
           in
             if r < 0 then x :: l
             else if r > 0 then y :: insert_clause x ys
             else l
           end

  (* form unique clausal axioms excluding tautologies *)
  fun unicl a =
    case a of
         nil => nil
       | p :: ps =>
           let val x = unicl ps
               val cp = clause p
           in
             if tautclause cp then x else insert_clause cp x
           end

  fun clauses f = unicl (split (disin (negin (elim f))) nil)

  fun sum_list l =
    case l of
         nil => 0
       | x :: xs => x + sum_list xs

  (* number of clauses plus the sum of all their literals *)
  fun check cs =
    case cs of
         nil => 0
       | Clause (c, a) :: rest => 1 + sum_list c + sum_list a + check rest

  (* (a = a = a) as parsed by NoFib's clausify: a = (a = a) *)
  fun eqv3 v = Eqv (Sym v, Eqv (Sym v, Sym v))

  (* (a = a = a) = (a = a = a) = (a = a = a) *)
  fun formula v = Eqv (eqv3 v, Eqv (eqv3 v, eqv3 v))

  fun loop i acc =
    if i = 0 then acc
    else loop (i - 1) (acc + check (clauses (formula i)))

  fun main_loop iters n =
    let val res = loop n 0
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
