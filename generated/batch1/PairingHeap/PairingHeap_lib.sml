structure PairingHeap = struct
  (* Pairing heap (Okasaki, Purely Functional Data Structures, Section 5.5) *)

  datatype heap = E | T of int * heap list

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun make_list n x =
    if n = 0 then nil
    else
      let val y = lcg x
      in y :: make_list (n - 1) y
      end

  fun find_min h =
    case h of
         E => ~1
       | T (x, _) => x

  fun merge h1 h2 =
    case (h1, h2) of
         (E, _) => h2
       | (_, E) => h1
       | (T (x, hs1), T (y, hs2)) =>
           if x <= y then T (x, h2 :: hs1) else T (y, h1 :: hs2)

  fun insert x h = merge (T (x, nil)) h

  fun merge_pairs hs =
    case hs of
         nil => E
       | [h] => h
       | h1 :: h2 :: hs2 => merge (merge h1 h2) (merge_pairs hs2)

  fun delete_min h =
    case h of
         E => E
       | T (_, hs) => merge_pairs hs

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
