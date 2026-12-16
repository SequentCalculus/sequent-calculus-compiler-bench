structure Sudoku = struct
  (* Richard Bird's Sudoku solver ("Functional Pearl: A program to solve Sudoku", JFP 2006).
     A matrix is a list of rows; the choices matrix holds a list of candidate digits per cell. *)

  (* ---- puzzles (81 cells, 0 = blank) ---- *)

  (* Example puzzle from the Wikipedia article "Sudoku" (public domain). *)
  fun puzzle1 () =
    [5, 3, 0, 0, 7, 0, 0, 0, 0,
     6, 0, 0, 1, 9, 5, 0, 0, 0,
     0, 9, 8, 0, 0, 0, 0, 6, 0,
     8, 0, 0, 0, 6, 0, 0, 0, 3,
     4, 0, 0, 8, 0, 3, 0, 0, 1,
     7, 0, 0, 0, 2, 0, 0, 0, 6,
     0, 6, 0, 0, 0, 0, 2, 8, 0,
     0, 0, 0, 4, 1, 9, 0, 0, 5,
     0, 0, 0, 0, 8, 0, 0, 7, 9]

  (* Project Euler problem 96, grid 01 (also the first example in Norvig's "Solving Every Sudoku Puzzle"). *)
  fun puzzle2 () =
    [0, 0, 3, 0, 2, 0, 6, 0, 0,
     9, 0, 0, 3, 0, 5, 0, 0, 1,
     0, 0, 1, 8, 0, 6, 4, 0, 0,
     0, 0, 8, 1, 0, 2, 9, 0, 0,
     7, 0, 0, 0, 0, 0, 0, 0, 8,
     0, 0, 6, 7, 0, 8, 2, 0, 0,
     0, 0, 2, 6, 0, 9, 5, 0, 0,
     8, 0, 0, 2, 0, 3, 0, 0, 9,
     0, 0, 5, 0, 1, 0, 3, 0, 0]

  (* First puzzle of the "top95" collection (the second example in Norvig's essay). *)
  fun puzzle3 () =
    [4, 0, 0, 0, 0, 0, 8, 0, 5,
     0, 3, 0, 0, 0, 0, 0, 0, 0,
     0, 0, 0, 7, 0, 0, 0, 0, 0,
     0, 2, 0, 0, 0, 0, 0, 6, 0,
     0, 0, 0, 0, 8, 0, 4, 0, 0,
     0, 0, 0, 0, 1, 0, 0, 0, 0,
     0, 0, 0, 6, 0, 3, 0, 7, 0,
     5, 0, 0, 2, 0, 0, 0, 0, 0,
     1, 0, 4, 0, 0, 0, 0, 0, 0]

  fun puzzles () = [puzzle1 (), puzzle2 (), puzzle3 ()]

  (* Renames the digits (d -> ((d + r) mod 9) + 1) so that every repetition r solves a different
     but equally hard puzzle. *)
  fun relabel p r =
    case p of
         nil => nil
       | d :: ds => if d = 0 then 0 :: relabel ds r else (((d + r) mod 9) + 1) :: relabel ds r

  (* ---- generic list functions ---- *)

  fun take_n l k =
    if k = 0 then nil
    else
      case l of
           nil => nil
         | x :: xs => x :: take_n xs (k - 1)

  fun drop_n l k =
    if k = 0 then l
    else
      case l of
           nil => nil
         | _ :: xs => drop_n xs (k - 1)

  fun append_list l1 l2 =
    case l1 of
         nil => l2
       | x :: xs => x :: append_list xs l2

  fun concat_all l =
    case l of
         nil => nil
       | x :: xs => append_list x (concat_all xs)

  fun map_concat l =
    case l of
         nil => nil
       | x :: xs => concat_all x :: map_concat xs

  fun chop k l =
    case l of
         nil => nil
       | _ :: _ => take_n l k :: chop k (drop_n l k)

  fun map_chop k l =
    case l of
         nil => nil
       | x :: xs => chop k x :: map_chop k xs

  (* ---- rows, columns and boxes ---- *)

  fun singletons l =
    case l of
         nil => nil
       | x :: xs => [x] :: singletons xs

  fun zip_cons l m =
    case (l, m) of
         (nil, _) => nil
       | (_, nil) => nil
       | (x :: xs, r :: rs) => (x :: r) :: zip_cons xs rs

  fun cols m =
    case m of
         nil => nil
       | [xs] => singletons xs
       | xs :: xss => zip_cons xs (cols xss)

  fun map_cols l =
    case l of
         nil => nil
       | x :: xs => cols x :: map_cols xs

  (* boxs = unpack . map cols . pack *)
  fun boxs m = map_concat (concat_all (map_cols (chop 3 (map_chop 3 m))))

  (* ---- choices and pruning ---- *)

  fun digits_from i = if 9 < i then nil else i :: digits_from (i + 1)

  fun choice_row r =
    case r of
         nil => nil
       | d :: ds => if d = 0 then digits_from 1 :: choice_row ds else [d] :: choice_row ds

  fun choices g =
    case g of
         nil => nil
       | r :: rs => choice_row r :: choices rs

  (* The digits of the fixed (singleton) cells of a row. *)
  fun singles r =
    case r of
         nil => nil
       | [d] :: cs => d :: singles cs
       | _ :: cs => singles cs

  fun remove_one y xs =
    case xs of
         nil => nil
       | x :: rest => if x = y then rest else x :: remove_one y rest

  (* xs \\ ys *)
  fun diff xs ys =
    case ys of
         nil => xs
       | y :: rest => diff (remove_one y xs) rest

  fun minus xs ys =
    case xs of
         [_] => xs
       | _ => diff xs ys

  fun reduce_with r s =
    case r of
         nil => nil
       | c :: cs => minus c s :: reduce_with cs s

  fun reduce_row r = reduce_with r (singles r)

  fun map_reduce m =
    case m of
         nil => nil
       | r :: rs => reduce_row r :: map_reduce rs

  (* prune = pruneBy boxs . pruneBy cols . pruneBy rows, with pruneBy f = f . map reduce . f *)
  fun prune m =
    let val m1 = map_reduce m
        val m2 = cols (map_reduce (cols m1))
    in
      boxs (map_reduce (boxs m2))
    end

  (* ---- search ---- *)

  fun is_member x l =
    case l of
         nil => false
       | y :: ys => if x = y then true else is_member x ys

  fun nodups l =
    case l of
         nil => true
       | x :: xs => if is_member x xs then false else nodups xs

  fun all_consistent m =
    case m of
         nil => true
       | r :: rs => if nodups (singles r) then all_consistent rs else false

  fun safe m =
    if all_consistent m then
      if all_consistent (cols m) then all_consistent (boxs m) else false
    else false

  fun void_row r =
    case r of
         nil => false
       | nil :: _ => true
       | _ :: cs => void_row cs

  fun is_void m =
    case m of
         nil => false
       | r :: rs => if void_row r then true else is_void rs

  fun blocked m =
    if is_void m then true else if safe m then false else true

  fun len l =
    case l of
         nil => 0
       | _ :: xs => 1 + len xs

  fun complete_row r =
    case r of
         nil => true
       | c :: cs => if len c = 1 then complete_row cs else false

  fun complete m =
    case m of
         nil => true
       | r :: rs => if complete_row r then complete rs else false

  (* minimum (filter (/= 1) (map length (concat m))), starting from acc *)
  fun min_count_row r acc =
    case r of
         nil => acc
       | c :: cs =>
           let val n = len c
           in
             if n = 1 then min_count_row cs acc
             else if n < acc then min_count_row cs n
             else min_count_row cs acc
           end

  fun min_count m acc =
    case m of
         nil => acc
       | r :: rs => min_count rs (min_count_row r acc)

  fun has_best r n =
    case r of
         nil => false
       | c :: cs => if len c = n then true else has_best cs n

  fun cons_each x l =
    case l of
         nil => nil
       | y :: ys => (x :: y) :: cons_each x ys

  (* One row per candidate digit d of the cell: [d] :: rest *)
  fun fix_cell ds rest =
    case ds of
         nil => nil
       | d :: more => ([d] :: rest) :: fix_cell more rest

  fun expand_row r n =
    case r of
         nil => nil
       | c :: cs => if len c = n then fix_cell c cs else cons_each c (expand_row cs n)

  (* One list per element x of l: x :: rest *)
  fun with_tail l rest =
    case l of
         nil => nil
       | x :: xs => (x :: rest) :: with_tail xs rest

  fun expand_rows m n =
    case m of
         nil => nil
       | r :: rs => if has_best r n then with_tail (expand_row r n) rs else cons_each r (expand_rows rs n)

  (* Expand the first cell with the fewest (> 1) choices. *)
  fun expand m = expand_rows m (min_count m 10)

  fun collapse_row r =
    case r of
         nil => nil
       | nil :: cs => 0 :: collapse_row cs
       | (d :: _) :: cs => d :: collapse_row cs

  fun collapse m =
    case m of
         nil => nil
       | r :: rs => collapse_row r :: collapse rs

  fun search m =
    if blocked m then nil
    else if complete m then [collapse m]
    else search_each (expand m)

  and search_each ms =
    case ms of
         nil => nil
       | m :: rest => append_list (search (prune m)) (search_each rest)

  fun solve g = search (prune (choices g))

  (* ---- benchmark driver ---- *)

  fun checksum_row r acc =
    case r of
         nil => acc
       | d :: ds => checksum_row ds (((acc * 31) + d) mod 1000000007)

  fun checksum_grid g acc =
    case g of
         nil => acc
       | r :: rs => checksum_grid rs (checksum_row r acc)

  fun checksum_grids gs acc =
    case gs of
         nil => acc
       | g :: rest => checksum_grids rest (checksum_grid g acc)

  fun solve_all ps r acc =
    case ps of
         nil => acc
       | p :: rest => solve_all rest r (checksum_grids (solve (chop 9 (relabel p r))) acc)

  fun run_loop r n ps acc =
    if n < r then acc else run_loop (r + 1) n ps (solve_all ps r acc)

  fun run_bench n = run_loop 1 n (puzzles ()) 0

  fun main_loop iters n =
    let val res = run_bench n
    in
      if iters = 1 then
        print ((Int.toString res) ^ "\n")
      else main_loop (iters - 1) n
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val n = valOf (Int.fromString (hd (tl args)))
    in
      main_loop iters n
    end
end
