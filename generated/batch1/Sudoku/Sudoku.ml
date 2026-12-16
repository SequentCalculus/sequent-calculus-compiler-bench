(* Richard Bird's Sudoku solver ("Functional Pearl: A program to solve Sudoku", JFP 2006).
   A matrix is a list of rows; the choices matrix holds a list of candidate digits per cell. *)

(* ---- puzzles (81 cells, 0 = blank) ---- *)

(* Example puzzle from the Wikipedia article "Sudoku" (public domain). *)
let puzzle1 () =
  [5; 3; 0; 0; 7; 0; 0; 0; 0;
   6; 0; 0; 1; 9; 5; 0; 0; 0;
   0; 9; 8; 0; 0; 0; 0; 6; 0;
   8; 0; 0; 0; 6; 0; 0; 0; 3;
   4; 0; 0; 8; 0; 3; 0; 0; 1;
   7; 0; 0; 0; 2; 0; 0; 0; 6;
   0; 6; 0; 0; 0; 0; 2; 8; 0;
   0; 0; 0; 4; 1; 9; 0; 0; 5;
   0; 0; 0; 0; 8; 0; 0; 7; 9]

(* Project Euler problem 96, grid 01 (also the first example in Norvig's "Solving Every Sudoku Puzzle"). *)
let puzzle2 () =
  [0; 0; 3; 0; 2; 0; 6; 0; 0;
   9; 0; 0; 3; 0; 5; 0; 0; 1;
   0; 0; 1; 8; 0; 6; 4; 0; 0;
   0; 0; 8; 1; 0; 2; 9; 0; 0;
   7; 0; 0; 0; 0; 0; 0; 0; 8;
   0; 0; 6; 7; 0; 8; 2; 0; 0;
   0; 0; 2; 6; 0; 9; 5; 0; 0;
   8; 0; 0; 2; 0; 3; 0; 0; 9;
   0; 0; 5; 0; 1; 0; 3; 0; 0]

(* First puzzle of the "top95" collection (the second example in Norvig's essay). *)
let puzzle3 () =
  [4; 0; 0; 0; 0; 0; 8; 0; 5;
   0; 3; 0; 0; 0; 0; 0; 0; 0;
   0; 0; 0; 7; 0; 0; 0; 0; 0;
   0; 2; 0; 0; 0; 0; 0; 6; 0;
   0; 0; 0; 0; 8; 0; 4; 0; 0;
   0; 0; 0; 0; 1; 0; 0; 0; 0;
   0; 0; 0; 6; 0; 3; 0; 7; 0;
   5; 0; 0; 2; 0; 0; 0; 0; 0;
   1; 0; 4; 0; 0; 0; 0; 0; 0]

let puzzles () = [puzzle1 (); puzzle2 (); puzzle3 ()]

(* Renames the digits (d -> ((d + r) mod 9) + 1) so that every repetition r solves a different
   but equally hard puzzle. *)
let rec relabel p r =
  match p with
    | [] -> []
    | d :: ds -> if d = 0 then 0 :: relabel ds r else (((d + r) mod 9) + 1) :: relabel ds r

(* ---- generic list functions ---- *)

let rec take_n l k =
  if k = 0 then []
  else
    match l with
      | [] -> []
      | x :: xs -> x :: take_n xs (k - 1)

let rec drop_n l k =
  if k = 0 then l
  else
    match l with
      | [] -> []
      | _ :: xs -> drop_n xs (k - 1)

let rec append_list l1 l2 =
  match l1 with
    | [] -> l2
    | x :: xs -> x :: append_list xs l2

let rec concat_all l =
  match l with
    | [] -> []
    | x :: xs -> append_list x (concat_all xs)

let rec map_concat l =
  match l with
    | [] -> []
    | x :: xs -> concat_all x :: map_concat xs

let rec chop k l =
  match l with
    | [] -> []
    | _ :: _ -> take_n l k :: chop k (drop_n l k)

let rec map_chop k l =
  match l with
    | [] -> []
    | x :: xs -> chop k x :: map_chop k xs

(* ---- rows, columns and boxes ---- *)

let rec singletons l =
  match l with
    | [] -> []
    | x :: xs -> [x] :: singletons xs

let rec zip_cons l m =
  match (l, m) with
    | ([], _) -> []
    | (_, []) -> []
    | (x :: xs, r :: rs) -> (x :: r) :: zip_cons xs rs

let rec cols m =
  match m with
    | [] -> []
    | [xs] -> singletons xs
    | xs :: xss -> zip_cons xs (cols xss)

let rec map_cols l =
  match l with
    | [] -> []
    | x :: xs -> cols x :: map_cols xs

(* boxs = unpack . map cols . pack *)
let boxs m = map_concat (concat_all (map_cols (chop 3 (map_chop 3 m))))

(* ---- choices and pruning ---- *)

let rec digits_from i = if 9 < i then [] else i :: digits_from (i + 1)

let rec choice_row r =
  match r with
    | [] -> []
    | d :: ds -> if d = 0 then digits_from 1 :: choice_row ds else [d] :: choice_row ds

let rec choices g =
  match g with
    | [] -> []
    | r :: rs -> choice_row r :: choices rs

(* The digits of the fixed (singleton) cells of a row. *)
let rec singles r =
  match r with
    | [] -> []
    | [d] :: cs -> d :: singles cs
    | _ :: cs -> singles cs

let rec remove_one y xs =
  match xs with
    | [] -> []
    | x :: rest -> if x = y then rest else x :: remove_one y rest

(* xs \\ ys *)
let rec diff xs ys =
  match ys with
    | [] -> xs
    | y :: rest -> diff (remove_one y xs) rest

let minus xs ys =
  match xs with
    | [_] -> xs
    | _ -> diff xs ys

let rec reduce_with r s =
  match r with
    | [] -> []
    | c :: cs -> minus c s :: reduce_with cs s

let reduce_row r = reduce_with r (singles r)

let rec map_reduce m =
  match m with
    | [] -> []
    | r :: rs -> reduce_row r :: map_reduce rs

(* prune = pruneBy boxs . pruneBy cols . pruneBy rows, with pruneBy f = f . map reduce . f *)
let prune m =
  let m1 = map_reduce m in
  let m2 = cols (map_reduce (cols m1)) in
  boxs (map_reduce (boxs m2))

(* ---- search ---- *)

let rec is_member x l =
  match l with
    | [] -> false
    | y :: ys -> if x = y then true else is_member x ys

let rec nodups l =
  match l with
    | [] -> true
    | x :: xs -> if is_member x xs then false else nodups xs

let rec all_consistent m =
  match m with
    | [] -> true
    | r :: rs -> if nodups (singles r) then all_consistent rs else false

let safe m =
  if all_consistent m then
    if all_consistent (cols m) then all_consistent (boxs m) else false
  else false

let rec void_row r =
  match r with
    | [] -> false
    | [] :: _ -> true
    | _ :: cs -> void_row cs

let rec is_void m =
  match m with
    | [] -> false
    | r :: rs -> if void_row r then true else is_void rs

let blocked m =
  if is_void m then true else if safe m then false else true

let rec len l =
  match l with
    | [] -> 0
    | _ :: xs -> 1 + len xs

let rec complete_row r =
  match r with
    | [] -> true
    | c :: cs -> if len c = 1 then complete_row cs else false

let rec complete m =
  match m with
    | [] -> true
    | r :: rs -> if complete_row r then complete rs else false

(* minimum (filter (/= 1) (map length (concat m))), starting from acc *)
let rec min_count_row r acc =
  match r with
    | [] -> acc
    | c :: cs ->
        let n = len c in
        if n = 1 then min_count_row cs acc
        else if n < acc then min_count_row cs n
        else min_count_row cs acc

let rec min_count m acc =
  match m with
    | [] -> acc
    | r :: rs -> min_count rs (min_count_row r acc)

let rec has_best r n =
  match r with
    | [] -> false
    | c :: cs -> if len c = n then true else has_best cs n

let rec cons_each x l =
  match l with
    | [] -> []
    | y :: ys -> (x :: y) :: cons_each x ys

(* One row per candidate digit d of the cell: [d] :: rest *)
let rec fix_cell ds rest =
  match ds with
    | [] -> []
    | d :: more -> ([d] :: rest) :: fix_cell more rest

let rec expand_row r n =
  match r with
    | [] -> []
    | c :: cs -> if len c = n then fix_cell c cs else cons_each c (expand_row cs n)

(* One list per element x of l: x :: rest *)
let rec with_tail l rest =
  match l with
    | [] -> []
    | x :: xs -> (x :: rest) :: with_tail xs rest

let rec expand_rows m n =
  match m with
    | [] -> []
    | r :: rs -> if has_best r n then with_tail (expand_row r n) rs else cons_each r (expand_rows rs n)

(* Expand the first cell with the fewest (> 1) choices. *)
let expand m = expand_rows m (min_count m 10)

let rec collapse_row r =
  match r with
    | [] -> []
    | [] :: cs -> 0 :: collapse_row cs
    | (d :: _) :: cs -> d :: collapse_row cs

let rec collapse m =
  match m with
    | [] -> []
    | r :: rs -> collapse_row r :: collapse rs

let rec search m =
  if blocked m then []
  else if complete m then [collapse m]
  else search_each (expand m)

and search_each ms =
  match ms with
    | [] -> []
    | m :: rest -> append_list (search (prune m)) (search_each rest)

let solve g = search (prune (choices g))

(* ---- benchmark driver ---- *)

let rec checksum_row r acc =
  match r with
    | [] -> acc
    | d :: ds -> checksum_row ds (((acc * 31) + d) mod 1000000007)

let rec checksum_grid g acc =
  match g with
    | [] -> acc
    | r :: rs -> checksum_grid rs (checksum_row r acc)

let rec checksum_grids gs acc =
  match gs with
    | [] -> acc
    | g :: rest -> checksum_grids rest (checksum_grid g acc)

let rec solve_all ps r acc =
  match ps with
    | [] -> acc
    | p :: rest -> solve_all rest r (checksum_grids (solve (chop 9 (relabel p r))) acc)

let rec run_loop r n ps acc =
  if n < r then acc else run_loop (r + 1) n ps (solve_all ps r acc)

let run n = run_loop 1 n (puzzles ()) 0

let rec main_loop iters n =
  let res = run n in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
