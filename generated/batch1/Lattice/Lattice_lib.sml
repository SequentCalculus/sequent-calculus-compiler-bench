structure Lattice = struct
  datatype order = Less | More | Equal | Uncomparable

  (* lattice elements: atoms (the base lattice) or sequences of elements (maps) *)
  datatype elem = Atom of int | Tup of elem list

  datatype pair = Pair of elem * elem

  datatype lattice = Lattice of elem list * (elem -> elem -> order)

  fun lex_fixed base fixed lhs rhs =
    case (lhs, rhs) of
         (nil, _) => fixed
       | (_, nil) => Uncomparable
       | (l :: ls, r :: rs) =>
           let val probe = base l r
           in
             if probe = Equal orelse probe = fixed then lex_fixed base fixed ls rs
             else Uncomparable
           end

  fun lex_first base lhs rhs =
    case (lhs, rhs) of
         (nil, _) => Equal
       | (_, nil) => Uncomparable
       | (l :: ls, r :: rs) =>
           (case base l r of
                 Less => lex_fixed base Less ls rs
               | More => lex_fixed base More ls rs
               | Equal => lex_first base ls rs
               | Uncomparable => Uncomparable)

  (* comparison of sequences, given a comparison of their components *)
  fun lexico base =
    fn lhs => fn rhs =>
      case (lhs, rhs) of
           (Tup ls, Tup rs) => lex_first base ls rs
         | _ => Uncomparable

  fun rev_loop l acc =
    case l of
         nil => acc
       | x :: xs => rev_loop xs (x :: acc)

  fun zulu_select_a test ac lst =
    case lst of
         nil => rev_loop ac nil
       | head :: tail =>
           if test head then zulu_select_a test (head :: ac) tail
           else zulu_select_a test ac tail

  (* select the elements of a list which pass a test *)
  fun zulu_select test lst = zulu_select_a test nil lst

  fun select_map_a test ac lst =
    case lst of
         nil => rev_loop ac nil
       | (head as Pair (_, t)) :: tail =>
           if test head then select_map_a test (t :: ac) tail
           else select_map_a test ac tail

  (* select the pairs of a list which pass a test and take their second components *)
  fun select_map test lst = select_map_a test nil lst

  fun map_and func lst =
    case lst of
         nil => true
       | x :: xs => if func x then map_and func xs else false

  fun lattice_elems (Lattice (elems, _)) = elems

  fun lattice_cmp (Lattice (_, cmp)) = cmp

  (* the images allowed for new, given the partial map pas *)
  fun maps_1 source target pas new_elem =
    let val scmp = lattice_cmp source
        val tcmp = lattice_cmp target
        val less = select_map (fn (Pair (s, _)) => scmp s new_elem = Less) pas
        val more = select_map (fn (Pair (s, _)) => scmp s new_elem = More) pas
    in
      zulu_select
        (fn t =>
          map_and (fn t2 => case tcmp t2 t of Less => true | Equal => true | _ => false) less
          andalso map_and (fn t2 => case tcmp t2 t of More => true | Equal => true | _ => false) more)
        (lattice_elems target)
    end

  fun snds pas =
    case pas of
         nil => nil
       | Pair (_, t) :: ps => t :: snds ps

  fun append_elems l1 l2 =
    case l1 of
         nil => l2
       | x :: xs => x :: append_elems xs l2

  fun concat_elems ls =
    case ls of
         nil => nil
       | l :: rest => append_elems l (concat_elems rest)

  (* maps-rest with to-1 = (list (map cdr pas)) and to-collect = (apply append) *)
  fun maps_rest source target pas rest =
    case rest of
         nil => [Tup (snds pas)]
       | next :: rest1 =>
           concat_elems (maps_rest_map source target pas next rest1 (maps_1 source target pas next))

  and maps_rest_map source target pas next rest xs =
    case xs of
         nil => nil
       | x :: xs1 =>
           maps_rest source target (Pair (next, x) :: pas) rest
           :: maps_rest_map source target pas next rest xs1

  (* the lattice of monotone maps from source to target *)
  fun maps source target =
    Lattice (maps_rest source target nil (lattice_elems source), lexico (lattice_cmp target))

  fun sum l =
    case l of
         nil => 0
       | x :: xs => x + sum xs

  (* maps-rest with to-1 = 1 and to-collect = sum *)
  fun count_rest source target pas rest =
    case rest of
         nil => 1
       | next :: rest1 =>
           sum (count_rest_map source target pas next rest1 (maps_1 source target pas next))

  and count_rest_map source target pas next rest xs =
    case xs of
         nil => nil
       | x :: xs1 =>
           count_rest source target (Pair (next, x) :: pas) rest
           :: count_rest_map source target pas next rest xs1

  (* the number of monotone maps from source to target *)
  fun count_maps source target = count_rest source target nil (lattice_elems source)

  fun atoms i k =
    if i = k then nil else Atom i :: atoms (i + 1) k

  (* the k-element chain 0 < 1 < ... < k - 1 (the original uses k = 2: low < high) *)
  fun chain k =
    Lattice (atoms 0 k, fn lhs => fn rhs =>
      case (lhs, rhs) of
           (Atom a, Atom b) => if a = b then Equal else if a < b then Less else More
         | _ => Uncomparable)

  fun run_bench k =
    let val l2 = chain k
        val l3 = maps l2 l2
        val l4 = maps l3 l3
    in
      count_maps l2 l2 + count_maps l3 l3 + count_maps l2 l3 + count_maps l3 l2 + count_maps l4 l4
    end

  fun main_loop iters k =
    let val res = run_bench k
    in
      if iters = 1 then
        print ((Int.toString res) ^ "\n")
      else main_loop (iters - 1) k
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val k = valOf (Int.fromString (hd (tl args)))
    in
      main_loop iters k
    end
end
