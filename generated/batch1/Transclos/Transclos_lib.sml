structure Transclos = struct
  fun edges i n =
    if i = n then nil
    else
      let val rest = edges (i + 1) n
          val e = (i * n) + (((i * i) + 1) mod n)
      in
        if (i mod 2) = 0 then e :: ((i * n) + ((i + 1) mod n)) :: rest
        else e :: rest
      end

  fun length_list l =
    case l of
         nil => 0
       | _ :: xs => 1 + length_list xs

  fun take_list l k =
    if k = 0 then nil
    else
      case l of
           nil => nil
         | x :: xs => x :: take_list xs (k - 1)

  fun drop_list l k =
    if k = 0 then l
    else
      case l of
           nil => nil
         | _ :: xs => drop_list xs (k - 1)

  fun union_list xs ys =
    case xs of
         nil => ys
       | x :: xs2 =>
           (case ys of
                 nil => xs
               | y :: ys2 =>
                   if x < y then x :: union_list xs2 ys
                   else if y < x then y :: union_list xs ys2
                   else x :: union_list xs2 ys2)

  fun msort l len =
    if len <= 1 then l
    else
      let val half = len div 2
      in union_list (msort (take_list l half) half) (msort (drop_list l half) (len - half))
      end

  fun succs a b es n acc =
    case es of
         nil => acc
       | e :: es2 =>
           if (e div n) < b then succs a b es2 n acc
           else if (e div n) = b then ((a * n) + (e mod n)) :: succs a b es2 n acc
           else acc

  fun compose rs es n =
    case rs of
         nil => nil
       | r :: rs2 => succs (r div n) (r mod n) es n (compose rs2 es n)

  fun closure r es n len =
    let val c = compose r es n
        val r2 = union_list r (msort c (length_list c))
        val len2 = length_list r2
    in
      if len2 = len then len else closure r2 es n len2
    end

  fun run_bench n =
    let val e = edges 0 n
        val es = msort e (length_list e)
    in closure es es n (length_list es)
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
