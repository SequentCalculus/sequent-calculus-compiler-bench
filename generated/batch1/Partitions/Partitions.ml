let rec partitions n k =
  if n = 0 then 1
  else if n < 0 then 0
  else if k = 0 then 0
  else partitions (n - k) k + partitions n (k - 1)

let rec main_loop iters n =
  let res = partitions n n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
