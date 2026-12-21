let rec partitions n k =
  if n = 0 then 1
  else if n < 0 then 0
  else if k = 0 then 0
  else partitions (n - k) k + partitions n (k - 1)

let main =
  let n = int_of_string Sys.argv.(1) in
  let res = partitions n n in
  print_endline (string_of_int res)
