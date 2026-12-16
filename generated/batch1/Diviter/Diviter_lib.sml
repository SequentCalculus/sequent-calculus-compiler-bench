structure Diviter = struct
  exception OddNumber

  fun create_n n =
    if n = 0 then
      []
    else
      () :: (create_n (n - 1))

  fun len l =
    case l of
         nil => 0
       | _ :: xs => 1 + (len xs)

  fun iter_div2 l acc =
    case l of
         nil => acc
       | (x :: y :: ys) => iter_div2 ys (x :: acc)
       | _ => raise OddNumber

  fun main_loop iters n =
  let val res = len (iter_div2 (create_n n) nil)
  in
    if iters = 1
    then print ((Int.toString res) ^ "\n")
    else main_loop (iters - 1) n
  end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
    val n = valOf (Int.fromString (hd (tl args)))
  in
    main_loop iters n
  end
end
