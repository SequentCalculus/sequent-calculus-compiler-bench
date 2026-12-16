structure MatMult = struct
  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun make_row i j n =
    if j = n then nil else (lcg ((i * n) + j) mod 100) :: make_row i (j + 1) n

  fun make_matrix i n =
    if i = n then nil else make_row i 0 n :: make_matrix (i + 1) n

  fun heads m =
    case m of
         nil => nil
       | row :: rows =>
           (case row of
                 nil => heads rows
               | x :: _ => x :: heads rows)

  fun tails m =
    case m of
         nil => nil
       | row :: rows =>
           (case row of
                 nil => tails rows
               | _ :: xs => xs :: tails rows)

  fun transpose m =
    case m of
         nil => nil
       | row :: _ =>
           (case row of
                 nil => nil
               | _ :: _ => heads m :: transpose (tails m))

  fun dot xs ys acc =
    case xs of
         nil => acc
       | x :: xs2 =>
           (case ys of
                 nil => acc
               | y :: ys2 => dot xs2 ys2 (acc + (x * y)))

  fun mult_row row cols =
    case cols of
         nil => nil
       | col :: cols2 => dot row col 0 :: mult_row row cols2

  fun mult_rows rows cols =
    case rows of
         nil => nil
       | row :: rows2 => mult_row row cols :: mult_rows rows2 cols

  fun mult a b = mult_rows a (transpose b)

  fun sum_row row acc =
    case row of
         nil => acc
       | x :: xs => sum_row xs ((acc + x) mod 1000000007)

  fun sum_matrix m acc =
    case m of
         nil => acc
       | row :: rows => sum_matrix rows (sum_row row acc)

  fun run_bench n =
    let val a = make_matrix 0 n
    in sum_matrix (mult a a) 0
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
