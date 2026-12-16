exception Stop of int

type read = R of int * feeder
and feeder = int -> read

let dollar = 36

let newline = 10

(* The input: line i (1..n) consists of i dollars followed by a newline.
   The feeder is in line i with j dollars left; at the end of the input it stops with the sum `s`
   accumulated so far. *)
let rec feeder n i j : feeder =
 fun s ->
  if i > n then raise (Stop s)
  else if j = 0 then R (newline, feeder n (i + 1) (i + 1))
  else R (dollar, feeder n i (j - 1))

(* `a` counts the dollars of the current line; at a newline the count is emitted into the sum `s`. *)
let rec parse a s (f : feeder) =
  match f s with
    | R (c, next) ->
      if c = dollar then parse (a + 1) s next
      else if c = newline then parse 0 (s + a) next
      else s

let run n =
  try parse 0 0 (feeder n 1 1) with Stop s -> s

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
