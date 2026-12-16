(* Stack machine instructions. Binary operations pop b (top) and then a and push
   a OP b; Lt pushes 1 if a < b and 0 otherwise. Jz pops a value and jumps if it is 0.
   Load/Store access local slots; Halt returns the top of the stack. *)
type instr =
  | Push of int
  | Add
  | Sub
  | Mul
  | Mod
  | Lt
  | Jmp of int
  | Jz of int
  | Load of int
  | Store of int
  | Dup
  | Pop
  | Halt

let rec nth_instr prog i =
  match prog with
    | [] -> Halt
    | ins :: rest -> if i = 0 then ins else nth_instr rest (i - 1)

let rec nth_slot locals i =
  match locals with
    | [] -> 0
    | x :: rest -> if i = 0 then x else nth_slot rest (i - 1)

let rec set_slot locals i v =
  match locals with
    | [] -> []
    | x :: rest -> if i = 0 then v :: rest else x :: set_slot rest (i - 1) v

(* Operation codes: 0 = Add, 1 = Sub, 2 = Mul, 3 = Mod, 4 = Lt. *)
let arith op a b =
  if op = 0 then a + b
  else if op = 1 then a - b
  else if op = 2 then a * b
  else if op = 3 then a mod b
  else if a < b then 1
  else 0

let rec binary op prog pc stack locals =
  match stack with
    | b :: a :: s2 -> exec prog (pc + 1) (arith op a b :: s2) locals
    | _ -> -1

and exec prog pc stack locals =
  match nth_instr prog pc with
    | Push v -> exec prog (pc + 1) (v :: stack) locals
    | Add -> binary 0 prog pc stack locals
    | Sub -> binary 1 prog pc stack locals
    | Mul -> binary 2 prog pc stack locals
    | Mod -> binary 3 prog pc stack locals
    | Lt -> binary 4 prog pc stack locals
    | Jmp target -> exec prog target stack locals
    | Jz target ->
      (match stack with
        | [] -> -1
        | v :: s1 ->
          if v = 0 then exec prog target s1 locals
          else exec prog (pc + 1) s1 locals)
    | Load slot -> exec prog (pc + 1) (nth_slot locals slot :: stack) locals
    | Store slot ->
      (match stack with
        | [] -> -1
        | v :: s1 -> exec prog (pc + 1) s1 (set_slot locals slot v))
    | Dup ->
      (match stack with
        | [] -> -1
        | v :: s1 -> exec prog (pc + 1) (v :: v :: s1) locals)
    | Pop ->
      (match stack with
        | [] -> -1
        | _ :: s1 -> exec prog (pc + 1) s1 locals)
    | Halt ->
      (match stack with
        | [] -> -1
        | v :: _ -> v)

(* Computes acc = (acc * 31 + (i * i - i) % 7) % 1000000007 for i = 0..n-1.
   Slots: 0 = i, 1 = acc, 2 = n. *)
let program n =
  [ (* 0: n *)
    Push n; Store 2;
    (* 2: i = 0 *)
    Push 0; Store 0;
    (* 4: acc = 0 *)
    Push 0; Store 1;
    (* 6: if not (i < n) goto 29 *)
    Load 0; Load 2; Lt; Jz 29;
    (* 10: acc * 31 *)
    Load 1; Push 31; Mul;
    (* 13: (i * i - i) % 7 *)
    Load 0; Dup; Mul; Load 0; Sub; Push 7; Mod;
    (* 20: acc = (acc * 31 + (i * i - i) % 7) % 1000000007 *)
    Add; Push 1000000007; Mod; Store 1;
    (* 24: i = i + 1 *)
    Load 0; Push 1; Add; Store 0;
    (* 28: loop *)
    Jmp 6;
    (* 29: return acc *)
    Load 1; Load 0; Pop; Halt ]

let rec main_loop iters n =
  let res = exec (program n) 0 [] [0; 0; 0] in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) n

let main =
  let iters = int_of_string Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  main_loop iters n
