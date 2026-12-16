structure ParserCombinators = struct
  datatype token = Num of int | Plus | Times | LParen | RParen

  datatype result = Fail | Ok of int * token list

  type parser = token list -> result

  val modulus = 1000000007

  fun lcg x = ((x * 1103515245) + 12345) mod 2147483648

  (* Generate a random expression tree with n leaves from seed s and serialize it
     (right to left) onto the token list acc. The operands of `*` are parenthesized
     unless they are numbers. *)
  fun gen n s acc =
    if n = 1 then Num ((s div 65536) mod 1000) :: acc
    else
      let val k = 1 + ((s div 16) mod (n - 1))
      in
        if (s div 65536) mod 2 = 0 then
          gen k (lcg s) (Plus :: gen (n - k) (lcg (s + 1)) acc)
        else
          gen_paren k (lcg s) (Times :: gen_paren (n - k) (lcg (s + 1)) acc)
      end

  and gen_paren n s acc =
    if n = 1 then gen n s acc
    else LParen :: gen n s (RParen :: acc)

  fun token_code t =
    case t of
         Num _ => 0
       | Plus => 1
       | Times => 2
       | LParen => 3
       | RParen => 4

  (* Primitive parsers *)

  fun number () : parser = fn ts =>
    case ts of
         nil => Fail
       | t :: rest =>
           (case t of
                 Num v => Ok (v, rest)
               | Plus => Fail
               | Times => Fail
               | LParen => Fail
               | RParen => Fail)

  fun symbol code : parser = fn ts =>
    case ts of
         nil => Fail
       | t :: rest => if token_code t = code then Ok (0, rest) else Fail

  (* Combinators *)

  fun seq (p : parser) (q : parser) f : parser = fn ts =>
    case p ts of
         Fail => Fail
       | Ok (a, rest1) =>
           (case q rest1 of
                 Fail => Fail
               | Ok (b, rest2) => Ok (f a b, rest2))

  fun alt (p : parser) (q : parser) : parser = fn ts =>
    case p ts of
         Fail => q ts
       | Ok (v, rest) => Ok (v, rest)

  fun map (p : parser) f : parser = fn ts =>
    case p ts of
         Fail => Fail
       | Ok (v, rest) => Ok (f v, rest)

  fun many_loop (p : parser) f acc ts =
    case p ts of
         Fail => Ok (acc, ts)
       | Ok (v, rest) => many_loop p f (f acc v) rest

  (* Zero or more repetitions of p, folding the results with f starting from z. *)
  fun many (p : parser) z f : parser = fn ts => many_loop p f z ts

  fun keep_left () = fn (a : int) => fn (_ : int) => a

  fun keep_right () = fn (_ : int) => fn (b : int) => b

  fun add_mod () = fn a => fn b => (a + b) mod modulus

  fun mul_mod () = fn a => fn b => (a * b) mod modulus

  (* Grammar *)

  (* expr = term ('+' term)* *)
  fun expr () : parser =
    seq (term ()) (many (seq (symbol 1) (term ()) (keep_right ())) 0 (add_mod ())) (add_mod ())

  (* term = factor ('*' factor)* *)
  and term () : parser =
    seq (factor ()) (many (seq (symbol 2) (factor ()) (keep_right ())) 1 (mul_mod ())) (mul_mod ())

  (* factor = num | '(' expr ')' *)
  and factor () : parser =
    alt
      (map (number ()) (fn x => x mod modulus))
      (seq (symbol 3) (seq (delayed_expr ()) (symbol 4) (keep_left ())) (keep_right ()))

  (* The recursive reference to expr is delayed until parse time. *)
  and delayed_expr () : parser = fn ts => expr () ts

  fun parse_all ts =
    case expr () ts of
         Fail => ~1
       | Ok (v, rest) =>
           (case rest of
                 nil => v
               | _ :: _ => ~1)

  fun loop i n s acc =
    if i = 0 then acc
    else
      let val s1 = lcg s
      in loop (i - 1) n s1 ((acc + parse_all (gen n s1 nil)) mod modulus)
      end

  fun main_loop iters m n =
    let val res = loop m n 42 0
    in
      if iters = 1 then
        print ((Int.toString res) ^ "\n")
      else main_loop (iters - 1) m n
    end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
        val m = valOf (Int.fromString (hd (tl args)))
        val n = valOf (Int.fromString (hd (tl (tl args))))
    in
      main_loop iters m n
    end
end
