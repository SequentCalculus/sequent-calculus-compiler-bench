structure LeftistHeap = struct
  (* Leftist heap (Okasaki, Purely Functional Data Structures, Section 3.1) *)

  datatype heap = E | T of int * int * heap * heap

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun make_list n x =
    if n = 0 then nil
    else
      let val y = lcg x
      in y :: make_list (n - 1) y
      end

  fun rank h =
    case h of
         E => 0
       | T (r, _, _, _) => r

  fun make_t x a b =
    if rank a >= rank b then T (rank b + 1, x, a, b)
    else T (rank a + 1, x, b, a)

  fun merge h1 h2 =
    case (h1, h2) of
         (E, _) => h2
       | (_, E) => h1
       | (T (_, x, a1, b1), T (_, y, a2, b2)) =>
           if x <= y then make_t x a1 (merge b1 h2)
           else make_t y a2 (merge h1 b2)

  fun insert x h = merge (T (1, x, E, E)) h

  fun find_min h =
    case h of
         E => ~1
       | T (_, x, _, _) => x

  fun delete_min h =
    case h of
         E => E
       | T (_, _, a, b) => merge a b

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
