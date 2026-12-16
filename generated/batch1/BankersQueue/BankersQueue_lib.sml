structure BankersQueue = struct
  (* Okasaki's banker's queue (strict version): front list, rear list and their lengths,
     with the invariant |rear| <= |front|. *)
  datatype queue = Queue of int * int list * int * int list

  fun rev_loop l acc =
    case l of
         nil => acc
       | x :: xs => rev_loop xs (x :: acc)

  fun append l1 l2 =
    case l1 of
         nil => l2
       | x :: xs => x :: append xs l2

  val empty = Queue (0, nil, 0, nil)

  fun check lenf f lenr r =
    if lenr <= lenf then Queue (lenf, f, lenr, r)
    else Queue (lenf + lenr, append f (rev_loop r nil), 0, nil)

  fun push q x =
    case q of
         Queue (lenf, f, lenr, r) => check lenf f (lenr + 1) (x :: r)

  fun pop q =
    case q of
         Queue (lenf, f, lenr, r) =>
           (case f of
                 nil => (~1, q)
               | x :: xs => (x, check (lenf - 1) xs lenr r))

  fun length q =
    case q of
         Queue (lenf, _, _, _) => lenf

  fun drain q sum =
    if length q = 0 then sum
    else
      let val (x, q2) = pop q
      in drain q2 (((sum * 31) + x) mod 1000000007)
      end

  fun loop i n q sum =
    if n < i then drain q sum
    else
      let val (x, q2) = pop (push (push q i) (i + 1))
      in loop (i + 1) n q2 (((sum * 31) + x) mod 1000000007)
      end

  fun run_bench n = loop 1 n empty 0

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
