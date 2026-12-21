structure SumEuler = struct
  fun from_to m n = if n < m then nil else m :: from_to (m + 1) n

  fun map_list f l =
    case l of
         nil => nil
       | x :: xs => f x :: map_list f xs

  fun filter_list p l =
    case l of
         nil => nil
       | x :: xs => if p x then x :: filter_list p xs else filter_list p xs

  fun length_list l =
    case l of
         nil => 0
       | _ :: xs => 1 + length_list xs

  fun sum_list l =
    case l of
         nil => 0
       | x :: xs => x + sum_list xs

  fun hcf x y = if y = 0 then x else hcf y (x mod y)

  fun relprime x y = hcf x y = 1

  fun euler n = length_list (filter_list (fn y => relprime n y) (from_to 1 (n - 1)))

  fun sum_euler n = sum_list (map_list (fn k => euler k) (from_to 1 n))

  fun run_bench n = sum_euler n

  fun run args =
    let val n = valOf (Int.fromString (hd args))
        val res = run_bench n
    in
      print ((Int.toString res) ^ "\n")
    end
end
