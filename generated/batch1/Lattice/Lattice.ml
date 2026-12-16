type order = Less | More | Equal | Uncomparable

(* lattice elements: atoms (the base lattice) or sequences of elements (maps) *)
type elem = Atom of int | Tup of elem list

type pair = Pair of elem * elem

type lattice = Lattice of elem list * (elem -> elem -> order)

let rec lex_fixed base fixed lhs rhs =
  match (lhs, rhs) with
    | ([], _) -> fixed
    | (_, []) -> Uncomparable
    | (l :: ls, r :: rs) ->
        let probe = base l r in
        if probe = Equal || probe = fixed then lex_fixed base fixed ls rs
        else Uncomparable

let rec lex_first base lhs rhs =
  match (lhs, rhs) with
    | ([], _) -> Equal
    | (_, []) -> Uncomparable
    | (l :: ls, r :: rs) ->
        (match base l r with
          | Less -> lex_fixed base Less ls rs
          | More -> lex_fixed base More ls rs
          | Equal -> lex_first base ls rs
          | Uncomparable -> Uncomparable)

(* comparison of sequences, given a comparison of their components *)
let lexico base =
  fun lhs rhs ->
    match (lhs, rhs) with
      | (Tup ls, Tup rs) -> lex_first base ls rs
      | _ -> Uncomparable

let rec rev_loop l acc =
  match l with
    | [] -> acc
    | x :: xs -> rev_loop xs (x :: acc)

let rec zulu_select_a test ac lst =
  match lst with
    | [] -> rev_loop ac []
    | head :: tail ->
        if test head then zulu_select_a test (head :: ac) tail
        else zulu_select_a test ac tail

(* select the elements of a list which pass a test *)
let zulu_select test lst = zulu_select_a test [] lst

let rec select_map_a test ac lst =
  match lst with
    | [] -> rev_loop ac []
    | (Pair (_, t) as head) :: tail ->
        if test head then select_map_a test (t :: ac) tail
        else select_map_a test ac tail

(* select the pairs of a list which pass a test and take their second components *)
let select_map test lst = select_map_a test [] lst

let rec map_and func lst =
  match lst with
    | [] -> true
    | x :: xs -> if func x then map_and func xs else false

let lattice_elems (Lattice (elems, _)) = elems

let lattice_cmp (Lattice (_, cmp)) = cmp

(* the images allowed for new, given the partial map pas *)
let maps_1 source target pas new_elem =
  let scmp = lattice_cmp source in
  let tcmp = lattice_cmp target in
  let less = select_map (fun (Pair (s, _)) -> scmp s new_elem = Less) pas in
  let more = select_map (fun (Pair (s, _)) -> scmp s new_elem = More) pas in
  zulu_select
    (fun t ->
      map_and (fun t2 -> match tcmp t2 t with Less | Equal -> true | _ -> false) less
      && map_and (fun t2 -> match tcmp t2 t with More | Equal -> true | _ -> false) more)
    (lattice_elems target)

let rec snds pas =
  match pas with
    | [] -> []
    | Pair (_, t) :: ps -> t :: snds ps

let rec append_elems l1 l2 =
  match l1 with
    | [] -> l2
    | x :: xs -> x :: append_elems xs l2

let rec concat_elems ls =
  match ls with
    | [] -> []
    | l :: rest -> append_elems l (concat_elems rest)

(* maps-rest with to-1 = (list (map cdr pas)) and to-collect = (apply append) *)
let rec maps_rest source target pas rest =
  match rest with
    | [] -> [Tup (snds pas)]
    | next :: rest1 ->
        concat_elems (maps_rest_map source target pas next rest1 (maps_1 source target pas next))

and maps_rest_map source target pas next rest xs =
  match xs with
    | [] -> []
    | x :: xs1 ->
        maps_rest source target (Pair (next, x) :: pas) rest
        :: maps_rest_map source target pas next rest xs1

(* the lattice of monotone maps from source to target *)
let maps source target =
  Lattice (maps_rest source target [] (lattice_elems source), lexico (lattice_cmp target))

let rec sum l =
  match l with
    | [] -> 0
    | x :: xs -> x + sum xs

(* maps-rest with to-1 = 1 and to-collect = sum *)
let rec count_rest source target pas rest =
  match rest with
    | [] -> 1
    | next :: rest1 ->
        sum (count_rest_map source target pas next rest1 (maps_1 source target pas next))

and count_rest_map source target pas next rest xs =
  match xs with
    | [] -> []
    | x :: xs1 ->
        count_rest source target (Pair (next, x) :: pas) rest
        :: count_rest_map source target pas next rest xs1

(* the number of monotone maps from source to target *)
let count_maps source target = count_rest source target [] (lattice_elems source)

let rec atoms i k =
  if i = k then [] else Atom i :: atoms (i + 1) k

(* the k-element chain 0 < 1 < ... < k - 1 (the original uses k = 2: low < high) *)
let chain k =
  Lattice (atoms 0 k, fun lhs rhs ->
    match (lhs, rhs) with
      | (Atom a, Atom b) -> if a = b then Equal else if a < b then Less else More
      | _ -> Uncomparable)

let run k =
  let l2 = chain k in
  let l3 = maps l2 l2 in
  let l4 = maps l3 l3 in
  count_maps l2 l2 + count_maps l3 l3 + count_maps l2 l3 + count_maps l3 l2 + count_maps l4 l4

let rec main_loop iters k =
  let res = run k in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) k

let main =
  let iters = int_of_string Sys.argv.(1) in
  let k = int_of_string Sys.argv.(2) in
  main_loop iters k
