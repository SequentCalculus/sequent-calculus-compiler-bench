exception Return of int

let rec addc x y =
  if y = 0 then raise (Return x)
  else addc (x + 1) (y - 1)

let rec fibc x =
  if x = 0 then raise (Return 0)
  else if x - 1 = 0 then raise (Return 1)
  else
    addc
      (try fibc (x - 1) with Return i -> i)
      (try fibc (x - 2) with Return i -> i)

let rec main_loop iters n =
  let res = try fibc n with Return i -> i in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
