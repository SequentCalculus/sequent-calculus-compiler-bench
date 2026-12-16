(* Infinite streams; they are not memoized, so every uncons recomputes its result. *)
type cell = SCons of int * stream
and stream = unit -> cell

let rec nats i : stream = fun () -> SCons (i, nats (i + 1))

let rec map_stream f (s : stream) : stream =
 fun () ->
  match s () with SCons (x, rest) -> SCons (f x, map_stream f rest)

let rec filter_cell p c =
  match c with
  | SCons (x, rest) ->
      if p x then SCons (x, filter_stream p rest) else filter_cell p (rest ())

and filter_stream p (s : stream) : stream = fun () -> filter_cell p (s ())

let rec zip_with f (s1 : stream) (s2 : stream) : stream =
 fun () ->
  match s1 () with
  | SCons (x, rest1) -> (
      match s2 () with
      | SCons (y, rest2) -> SCons (f x y, zip_with f rest1 rest2))

(* Sum of the first n elements of s, modulo 1000000007. *)
let rec sum_take n (s : stream) acc =
  if n = 0 then acc
  else
    match s () with
    | SCons (x, rest) -> sum_take (n - 1) rest ((acc + x) mod 1000000007)

let run n =
  let s1 = map_stream (fun x -> (x * x) mod 1000) (nats 0) in
  let s2 = filter_stream (fun x -> x mod 3 <> 0) (nats 0) in
  let s3 = zip_with (fun x y -> x + y) s1 s2 in
  sum_take n s3 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
