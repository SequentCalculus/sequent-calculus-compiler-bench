type pos = Pos of int * int
type scored = Scored of int * pos

(* the knight moves in a fixed order (used to break ties) *)
let moves () =
  [Pos (1, 2); Pos (2, 1); Pos (2, -1); Pos (1, -2);
   Pos (-1, -2); Pos (-2, -1); Pos (-2, 1); Pos (-1, 2)]

let rec member (x : int) (y : int) l =
  match l with
    | [] -> false
    | Pos (px, py) :: ps -> if px = x && py = y then true else member x y ps

let on_board n x y = not (x < 1 || y < 1 || n < x || n < y)

(* unvisited squares reachable from (x, y), in move order *)
let rec candidates n x y ms visited =
  match ms with
    | [] -> []
    | Pos (dx, dy) :: rest ->
        let qx = x + dx in
        let qy = y + dy in
        if on_board n qx qy && not (member qx qy visited)
        then Pos (qx, qy) :: candidates n x y rest visited
        else candidates n x y rest visited

let rec length l =
  match l with
    | [] -> 0
    | _ :: ps -> 1 + length ps

(* number of onward moves from q *)
let degree n (Pos (x, y)) visited = length (candidates n x y (moves ()) visited)

(* stable insertion by degree *)
let rec insert s l =
  match (s, l) with
    | (_, []) -> [s]
    | (Scored (ds, _), (Scored (dh, _) as h) :: t) ->
        if dh <= ds then h :: insert s t else s :: l

let rec sort_loop n cs visited acc =
  match cs with
    | [] -> acc
    | q :: qs -> sort_loop n qs visited (insert (Scored (degree n q visited, q)) acc)

(* Warnsdorff ordering of the next squares *)
let next_moves n (Pos (x, y)) visited =
  sort_loop n (candidates n x y (moves ()) visited) visited []

let rec try_moves n l visited count =
  match l with
    | [] -> None
    | Scored (_, q) :: rest ->
        (match dfs n q (q :: visited) (count + 1) with
          | None -> try_moves n rest visited count
          | Some t -> Some t)

(* depth-first search with backtracking; visited is the path in reverse order *)
and dfs n p visited count =
  if count = n * n then Some visited
  else try_moves n (next_moves n p visited) visited count

let rec rev_loop l acc =
  match l with
    | [] -> acc
    | p :: ps -> rev_loop ps (p :: acc)

let rec checksum n l acc =
  match l with
    | [] -> acc
    | Pos (x, y) :: ps -> checksum n ps (((acc * 31) + ((x * n) + y)) mod 1000000007)

let knights n =
  let start = Pos (1, 1) in
  match dfs n start [start] 1 with
    | None -> 0
    | Some t -> checksum n (rev_loop t []) 0

let rec main_loop iters n =
  let res = knights n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
