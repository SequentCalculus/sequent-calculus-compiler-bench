structure SplayHeap = struct
  (* Splay heap (Okasaki, Purely Functional Data Structures, Section 5.4) *)

  datatype heap = E | T of heap * int * heap

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun make_list n x =
    if n = 0 then nil
    else
      let val y = lcg x
      in y :: make_list (n - 1) y
      end

  fun partition pivot t =
    case t of
         E => (E, E)
       | T (a, x, b) =>
           if x <= pivot then
             (case b of
                   E => (t, E)
                 | T (b1, y, b2) =>
                     if y <= pivot then
                       let val (small, big) = partition pivot b2
                       in (T (T (a, x, b1), y, small), big)
                       end
                     else
                       let val (small, big) = partition pivot b1
                       in (T (a, x, small), T (big, y, b2))
                       end)
           else
             (case a of
                   E => (E, t)
                 | T (a1, y, a2) =>
                     if y <= pivot then
                       let val (small, big) = partition pivot a2
                       in (T (a1, y, small), T (big, x, b))
                       end
                     else
                       let val (small, big) = partition pivot a1
                       in (small, T (big, y, T (a2, x, b)))
                       end)

  fun insert x t =
    let val (a, b) = partition x t
    in T (a, x, b)
    end

  fun find_min t =
    case t of
         E => ~1
       | T (E, x, _) => x
       | T (a, _, _) => find_min a

  fun delete_min t =
    case t of
         E => E
       | T (E, _, c) => c
       | T (T (E, _, b), y, c) => T (b, y, c)
       | T (T (a, x, b), y, c) => T (delete_min a, x, T (b, y, c))

  fun build l h =
    case l of
         nil => h
       | x :: xs => build xs (insert x h)

  (* repeatedly remove the minimum, producing the sorted list *)
  fun drain h =
    case h of
         E => nil
       | T _ => find_min h :: drain (delete_min h)

  fun heap_sort l = drain (build l E)

  fun checksum l acc =
    case l of
         nil => acc
       | x :: xs => checksum xs (((acc * 31) + x) mod 1000000007)

  fun run_bench n =
    let val l = make_list n 42
    in checksum (heap_sort l) 0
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
