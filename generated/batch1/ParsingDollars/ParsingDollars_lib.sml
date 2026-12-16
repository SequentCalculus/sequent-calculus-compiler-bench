structure ParsingDollars = struct
  structure CC = SMLofNJ.Cont

  datatype read = R of int * (int -> read)

  val dollar = 36

  val newline = 10

  (* The input: line i (1..n) consists of i dollars followed by a newline.
     The feeder is in line i with j dollars left; at the end of the input it stops by throwing
     the sum `s` accumulated so far to `k`. *)
  fun feeder n i j k = fn s =>
    if i > n then CC.throw k s
    else if j = 0 then R (newline, feeder n (i + 1) (i + 1) k)
    else R (dollar, feeder n i (j - 1) k)

  (* `a` counts the dollars of the current line; at a newline the count is emitted into the sum `s`. *)
  fun parse a s f =
    case f s of
         R (c, next) =>
           if c = dollar then parse (a + 1) s next
           else if c = newline then parse 0 (s + a) next
           else s

  fun run_bench n = CC.callcc (fn k => parse 0 0 (feeder n 1 1 k))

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
