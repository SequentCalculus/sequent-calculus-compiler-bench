structure FloydWarshall = struct
  (* All-pairs shortest paths on an n-node graph stored as a list of rows.
     The pairs (i, j) in row-major order consume the successive LCG states
     x_1, x_2, ... (x_0 = 42); with r = x / 65536 the weight of (i, j) is
       0 if i == j, else ((r / 10) % 100) + 1 if r % 10 < 3, else INF (no edge).
     Step k rebuilds the whole matrix as d[i][j] = min(d[i][j], d[i][k] + d[k][j]).
     The result is the sum of all finite distances modulo 1000000007. *)
  val inf = 1000000000

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  fun skip k x = if k = 0 then x else skip (k - 1) (lcg x)

  fun weight i j r =
    if i = j then 0
    else if r mod 10 < 3 then ((r div 10) mod 100) + 1
    else inf

  fun make_row i j n x =
    if j < n then
      let val y = lcg x
      in
        weight i j (y div 65536) :: make_row i (j + 1) n y
      end
    else nil

  fun make_rows i n x =
    if i < n then make_row i 0 n x :: make_rows (i + 1) n (skip n x)
    else nil

  fun min a b = if a < b then a else b

  fun nth l k =
    case l of
         nil => ~1
       | x :: xs => if k = 0 then x else nth xs (k - 1)

  fun nth_row m k =
    case m of
         nil => nil
       | row :: rows => if k = 0 then row else nth_row rows (k - 1)

  (* zip row i with row k *)
  fun relax_row row dik rowk =
    case row of
         nil => nil
       | dij :: rest =>
           (case rowk of
                 nil => nil
               | dkj :: rowk2 => min dij (dik + dkj) :: relax_row rest dik rowk2)

  (* map over the rows; d[i][k] is column k of row i *)
  fun relax_rows m rowk k =
    case m of
         nil => nil
       | row :: rows => relax_row row (nth row k) rowk :: relax_rows rows rowk k

  fun fw_loop k n m =
    if k < n then fw_loop (k + 1) n (relax_rows m (nth_row m k) k)
    else m

  fun sum_row row acc =
    case row of
         nil => acc
       | d :: rest =>
           if d < inf then sum_row rest ((acc + d) mod 1000000007)
           else sum_row rest acc

  fun sum_rows m acc =
    case m of
         nil => acc
       | row :: rows => sum_rows rows (sum_row row acc)

  fun run_bench n =
    let val m = make_rows 0 n 42
    in
      sum_rows (fw_loop 0 n m) 0
    end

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
