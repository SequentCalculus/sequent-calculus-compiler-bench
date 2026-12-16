structure Knights = struct
  datatype pos = Pos of int * int
  datatype scored = Scored of int * pos

  (* the knight moves in a fixed order (used to break ties) *)
  fun moves () =
    [Pos (1, 2), Pos (2, 1), Pos (2, ~1), Pos (1, ~2),
     Pos (~1, ~2), Pos (~2, ~1), Pos (~2, 1), Pos (~1, 2)]

  fun member x y l =
    case l of
         nil => false
       | Pos (px, py) :: ps => if px = x andalso py = y then true else member x y ps

  fun on_board n x y = not (x < 1 orelse y < 1 orelse n < x orelse n < y)

  (* unvisited squares reachable from (x, y), in move order *)
  fun candidates n x y ms visited =
    case ms of
         nil => nil
       | Pos (dx, dy) :: rest =>
           let val qx = x + dx
               val qy = y + dy
           in
             if on_board n qx qy andalso not (member qx qy visited)
             then Pos (qx, qy) :: candidates n x y rest visited
             else candidates n x y rest visited
           end

  fun length l =
    case l of
         nil => 0
       | _ :: ps => 1 + length ps

  (* number of onward moves from q *)
  fun degree n (Pos (x, y)) visited = length (candidates n x y (moves ()) visited)

  (* stable insertion by degree *)
  fun insert s l =
    case (s, l) of
         (_, nil) => [s]
       | (Scored (ds, _), (h as Scored (dh, _)) :: t) =>
           if dh <= ds then h :: insert s t else s :: l

  fun sort_loop n cs visited acc =
    case cs of
         nil => acc
       | q :: qs => sort_loop n qs visited (insert (Scored (degree n q visited, q)) acc)

  (* Warnsdorff ordering of the next squares *)
  fun next_moves n (Pos (x, y)) visited =
    sort_loop n (candidates n x y (moves ()) visited) visited nil

  fun try_moves n l visited count =
    case l of
         nil => NONE
       | Scored (_, q) :: rest =>
           (case dfs n q (q :: visited) (count + 1) of
                 NONE => try_moves n rest visited count
               | SOME t => SOME t)

  (* depth-first search with backtracking; visited is the path in reverse order *)
  and dfs n p visited count =
    if count = n * n then SOME visited
    else try_moves n (next_moves n p visited) visited count

  fun rev_loop l acc =
    case l of
         nil => acc
       | p :: ps => rev_loop ps (p :: acc)

  fun checksum n l acc =
    case l of
         nil => acc
       | Pos (x, y) :: ps => checksum n ps (((acc * 31) + ((x * n) + y)) mod 1000000007)

  fun knights n =
    let val start = Pos (1, 1)
    in
      case dfs n start [start] 1 of
           NONE => 0
         | SOME t => checksum n (rev_loop t nil) 0
    end

  fun main_loop iters n =
    let val res = knights n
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
