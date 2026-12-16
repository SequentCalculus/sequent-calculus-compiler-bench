type pair = P of int * int

(* A state monad over an int state. *)
type state = int -> pair
type kont = int -> state

let ret v : state = fun s -> P (v, s)

let bind (m : state) (f : kont) : state =
 fun s -> match m s with P (v, s2) -> f v s2

let get () : state = fun s -> P (s, s)

let put x : state = fun _ -> P (0, x)

(* for i = 1..n: get s; put ((s * 31) + i) mod 1000000007 *)
let rec loop i n : state =
  if i > n then ret 0
  else
    bind (get ()) (fun s ->
      bind (put (((s * 31) + i) mod 1000000007)) (fun _ -> loop (i + 1) n))

let run_loop n = match loop 1 n 0 with P (_, s) -> s

let rec main_loop iters n =
  let res = run_loop n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
