(* Functional queue: front list and reversed rear list. *)
type queue = Queue of int list * int list

let rec rev_loop l acc =
  match l with
    | [] -> acc
    | x :: xs -> rev_loop xs (x :: acc)

let push q x =
  match q with
    | Queue (f, r) -> Queue (f, x :: r)

let pop q =
  match q with
    | Queue ([], r) ->
        (match rev_loop r [] with
          | [] -> (-1, q)
          | x :: xs -> (x, Queue (xs, [])))
    | Queue (x :: xs, r) -> (x, Queue (xs, r))

let rec range i n =
  if n < i then [] else i :: range (i + 1) n

(* Move the first i people to the back of the queue. *)
let rec rotate q i =
  if i = 0 then q
  else
    let (x, q2) = pop q in
    rotate (push q2 x) (i - 1)

(* Eliminate every k-th person from a queue of `size` people; returns the survivor. *)
let rec survivor q size k =
  if size = 1 then fst (pop q)
  else
    let (_, q2) = pop (rotate q (k - 1)) in
    survivor q2 (size - 1) k

(* Sum of the survivors for k = 2..kmax. *)
let rec sum_survivors n k kmax acc =
  if kmax < k then acc
  else sum_survivors n (k + 1) kmax (acc + survivor (Queue (range 1 n, [])) n k)

let run n kmax = sum_survivors n 2 kmax 0

let rec main_loop iters n kmax =
  let res = run n kmax in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n kmax

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  let kmax = int_of_string Sys.argv.(3) in
  main_loop iters n kmax
