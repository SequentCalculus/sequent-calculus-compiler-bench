structure Josephus = struct
  (* Functional queue: front list and reversed rear list. *)
  datatype queue = Queue of int list * int list

  fun rev_loop l acc =
    case l of
         nil => acc
       | x :: xs => rev_loop xs (x :: acc)

  fun push q x =
    case q of
         Queue (f, r) => Queue (f, x :: r)

  fun pop q =
    case q of
         Queue (nil, r) =>
           (case rev_loop r nil of
                 nil => (~1, q)
               | x :: xs => (x, Queue (xs, nil)))
       | Queue (x :: xs, r) => (x, Queue (xs, r))

  fun range i n =
    if n < i then nil else i :: range (i + 1) n

  (* Move the first i people to the back of the queue. *)
  fun rotate q i =
    if i = 0 then q
    else
      let val (x, q2) = pop q
      in rotate (push q2 x) (i - 1)
      end

  (* Eliminate every k-th person from a queue of `size` people; returns the survivor. *)
  fun survivor q size k =
    if size = 1 then #1 (pop q)
    else
      let val (_, q2) = pop (rotate q (k - 1))
      in survivor q2 (size - 1) k
      end

  (* Sum of the survivors for k = 2..kmax. *)
  fun sum_survivors n k kmax acc =
    if kmax < k then acc
    else sum_survivors n (k + 1) kmax (acc + survivor (Queue (range 1 n, nil)) n k)

  fun run_bench n kmax = sum_survivors n 2 kmax 0

  fun run args =
    let val n = valOf (Int.fromString (hd args))
        val kmax = valOf (Int.fromString (hd (tl args)))
        val res = run_bench n kmax
    in
      print ((Int.toString res) ^ "\n")
    end
end
