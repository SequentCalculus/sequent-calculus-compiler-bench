structure Fannkuch = struct
  datatype step = Done | More of int list * int list

  fun range i n =
    if n < i then nil else i :: range (i + 1) n

  fun append_list l1 l2 =
    case l1 of
         nil => l2
       | x :: xs => x :: append_list xs l2

  (* Reverse the first h elements of l (acc collects them reversed). *)
  fun rev_prefix l h acc =
    if h = 0 then append_list acc l
    else
      case l of
           nil => acc
         | x :: xs => rev_prefix xs (h - 1) (x :: acc)

  fun count_flips perm acc =
    case perm of
         nil => acc
       | h :: _ =>
           if h = 1 then acc
           else count_flips (rev_prefix perm h nil) (acc + 1)

  fun insert_at l j x =
    if j = 0 then x :: l
    else
      case l of
           nil => [x]
         | y :: ys => y :: insert_at ys (j - 1) x

  (* Rotate the first m elements of perm to the left by one. *)
  fun rotate perm m =
    case perm of
         nil => nil
       | x :: xs => insert_at xs (m - 1) x

  (* Counters for the indices i..r-1 are reset to (index + 1), in front of rest. *)
  fun reset_counts i r rest =
    if i = r then rest else (i + 1) :: reset_counts (i + 1) r rest

  (* Next permutation, as in the reference program; counts holds the counters for indices r..n-1. *)
  fun next_perm perm r counts =
    case counts of
         nil => Done
       | c :: cs =>
           let val p = rotate perm (r + 1)
           in
             if 1 < c then More (p, reset_counts 1 r ((c - 1) :: cs))
             else next_perm p (r + 1) cs
           end

  fun fannkuch perm counts sign checksum maxflips =
    let val flips = count_flips perm 0
        val cs = checksum + (sign * flips)
        val mf = Int.max (maxflips, flips)
    in
      case next_perm perm 1 counts of
           Done => (cs * 100) + mf
         | More (p, c) => fannkuch p c (~ sign) cs mf
    end

  fun run_bench n = fannkuch (range 1 n) (range 2 n) 1 0 0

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
