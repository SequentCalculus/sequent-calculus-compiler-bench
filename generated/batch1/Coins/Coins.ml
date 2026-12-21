let coins () = [(250, 55); (100, 88); (25, 88); (10, 99); (5, 122); (1, 177)]

let rec pay v cs =
  if v = 0 then 1
  else
    match cs with
      | [] -> 0
      | (c, q) :: rest ->
          if v < c then pay v rest
          else
            let left =
              if q = 1 then pay (v - c) rest
              else pay (v - c) ((c, q - 1) :: rest)
            in
            left + pay v rest

let run v = pay v (coins ())

let main =
  let v = int_of_string Sys.argv.(1) in
  let res = run v in
  print_endline (string_of_int res)
