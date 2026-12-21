structure Church = struct
  type church = (int -> int) -> int -> int

  val zero : church = fn f => fn x => x

  fun succ (n : church) : church = fn f => fn x => f (n f x)

  fun add (m : church) (n : church) : church = fn f => fn x => m f (n f x)

  fun mul (m : church) (n : church) : church = fn f => fn x => m (fn y => n f y) x

  fun from_int i : church =
    if i = 0 then zero else succ (from_int (i - 1))

  fun to_int (n : church) = n (fn x => x + 1) 0

  fun loop i acc =
    if i = 0 then acc
    else
      let val c = from_int i
      in loop (i - 1) (acc + to_int (add (mul c c) c))
      end

  fun run args =
    let val n = valOf (Int.fromString (hd args))
        val res = loop n 0
    in
      print ((Int.toString res) ^ "\n")
    end
end
