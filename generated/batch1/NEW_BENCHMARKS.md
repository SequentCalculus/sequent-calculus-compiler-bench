# New benchmarks: gotchas and design decisions

This file documents the 60 benchmarks added to the suite: general gotchas, the cross-language policy, open points to
decide, and per-benchmark design decisions and review results. The runner ignores files in `suite/` that are not
directories, so this file does not interfere with it.

**Status.** Every benchmark is implemented in Fun (`.sc`), Rust, OCaml, SML (MLton and SML/NJ), Effekt and Koka (Ctak,
Fibc and TreeFind have no Rust version, like the existing `*Goto` benchmarks). For each one:
1. All variants were compiled and run on `test_args` and compared with `expected`, and the full `args` runs were
   compared across languages (all print the same value; the timings below come from that final check, on an ~8 GB
   WSL machine, so treat them as rough).
2. `expected` was cross-checked against an independent reference implementation in Python (not kept in the repo).
3. Two independent reviewers read every benchmark: one for algorithm fidelity and cross-language parity, one for
   expected values and robustness. Every finding was then verified and either fixed or rejected with a reason
   (recorded per benchmark below).

## Overview

| Benchmark | Suite | Languages | scc full run (s) | Slowest variant (s) |
|---|---|---|---|---|
| [BinaryTrees](#binarytrees) | custom | all | 1.94 | Rust 3.65 |
| [ProductEarly](#productearly) | custom | all | 1.19 | Koka 5.44 |
| [Church](#church) | custom | all | 1.39 | Effekt 1.59 |
| [BankersQueue](#bankersqueue) | custom | all | 0.75 | SML/NJ 5.47 |
| [Collatz](#collatz) | Folklore to Fact | all | 1.39 | Koka 1.41 |
| [InsertionSort](#insertionsort) | Folklore to Fact | all | 1.82 | Rust 7.51 |
| [Iterator](#iterator) | custom | all | 0.53 | Koka 1.70 |
| [Partitions](#partitions) | Folklore to Fact | all | 0.96 | Effekt 1.59 |
| [Pascal](#pascal) | Folklore to Fact | all | 0.75 | Effekt 1.28 |
| [RBTree](#rbtree) | custom | all | 0.85 | Rust 1.30 |
| [RBTreeCK](#rbtreeck) | custom | all | 0.86 | SML/NJ 3.52 |
| [AVLTree](#avltree) | custom | all | 1.18 | scc 1.18 |
| [SplayHeap](#splayheap) | custom | all | 1.39 | SML/NJ 2.77 |
| [LeftistHeap](#leftistheap) | custom | all | 0.76 | scc 0.76 |
| [BinomialHeap](#binomialheap) | custom | all | 0.44 | OCaml 0.64 |
| [PairingHeap](#pairingheap) | custom | all | 0.74 | OCaml 1.70 |
| [RandomAccessList](#randomaccesslist) | custom | all | 1.06 | scc 1.06 |
| [Zipper](#zipper) | custom | all | 1.30 | scc 1.30 |
| [CFold](#cfold) | custom | all | 0.96 | SML/NJ 23.10 |
| [Huffman](#huffman) | custom | all | 0.86 | SML/NJ 4.46 |
| [MergeSort](#mergesort) | Folklore to Fact | all | 0.54 | Effekt 0.64 |
| [QuickSort](#quicksort) | Folklore to Fact | all | 0.43 | Rust 0.86 |
| [TreeSort](#treesort) | Folklore to Fact | all | 0.85 | SML/NJ 1.83 |
| [Exp3](#exp3) | NoFib | all | 0.64 | Effekt 1.71 |
| [SumEuler](#sumeuler) | NoFib | all | 0.85 | scc 0.85 |
| [Coins](#coins) | NoFib | all | 0.76 | Effekt 2.13 |
| [MatMult](#matmult) | NoFib | all | 0.64 | SML/NJ 0.87 |
| [Transclos](#transclos) | NoFib | all | 0.65 | scc 0.65 |
| [Clausify](#clausify) | NoFib | all | 0.75 | scc 0.75 |
| [Knights](#knights) | custom | all | 0.64 | scc 0.64 |
| [Ctak](#ctak) | Folklore to Fact | no Rust | 0.97 | Koka 29.67 |
| [Fibc](#fibc) | Folklore to Fact | no Rust | 0.74 | Koka 22.99 |
| [Takr](#takr) | Folklore to Fact | all | 1.93 | scc 1.93 |
| [Diviter](#diviter) | Folklore to Fact | all | 1.18 | scc 1.18 |
| [Lattice](#lattice) | Folklore to Fact | all | 2.13 | scc 2.13 |
| [Generator](#generator) | custom | all | 0.96 | Koka 27.14 |
| [ParsingDollars](#parsingdollars) | custom | all | 0.44 | Koka 0.97 |
| [HandlerSieve](#handlersieve) | custom | all | 1.29 | Koka 6.67 |
| [Triples](#triples) | custom | all | 0.54 | Koka 48.42 |
| [Streams](#streams) | custom | all | 0.86 | Effekt 2.58 |
| [StateMonad](#statemonad) | custom | all | 0.76 | Rust 3.99 |
| [ParserCombinators](#parsercombinators) | custom | all | 0.88 | Effekt 1.72 |
| [TreeFind](#treefind) | custom | no Rust | 0.86 | Effekt 0.97 |
| [QueensCPS](#queenscps) | custom | all | 0.86 | Rust 2.16 |
| [Nbe](#nbe) | custom | all | 0.75 | Effekt 0.76 |
| [Interp](#interp) | custom | all | 0.54 | scc 0.54 |
| [BytecodeVM](#bytecodevm) | custom | all | 1.60 | scc 1.60 |
| [Unify](#unify) | custom | all | 1.40 | Rust 6.19 |
| [Dpll](#dpll) | custom | all | 0.75 | Rust 1.62 |
| [Sudoku](#sudoku) | custom | all | 0.96 | Rust 2.15 |
| [Knapsack](#knapsack) | Folklore to Fact | all | 1.30 | Effekt 1.50 |
| [Hanoi](#hanoi) | Folklore to Fact | all | 1.40 | SML/NJ 2.35 |
| [Josephus](#josephus) | Folklore to Fact | all | 0.98 | Effekt 2.90 |
| [Fannkuch](#fannkuch) | custom | all | 0.96 | Effekt 2.58 |
| [McCarthy91](#mccarthy91) | Folklore to Fact | all | 1.39 | scc 1.39 |
| [Hofstadter](#hofstadter) | Folklore to Fact | all | 0.96 | Effekt 1.08 |
| [MillerRabin](#millerrabin) | custom | all | 0.76 | MLton 0.87 |
| [Levenshtein](#levenshtein) | custom | all | 1.85 | scc 1.85 |
| [FloydWarshall](#floydwarshall) | custom | all | 0.43 | Effekt 1.50 |
| [Dijkstra](#dijkstra) | custom | all | 1.38 | scc 1.38 |

## Open points for the maintainer

Things that were deliberately left as they are but deserve a decision or at least awareness:

- **Timing targets (all benchmarks):** in the final check, scc ran slightly under the 0.5 s target for BinomialHeap
  (0.44 s), QuickSort (0.43 s), ParsingDollars (0.44 s) and FloydWarshall (0.43 s), and slightly over 2 s for Lattice
  (2.13 s). Timings on this machine varied by up to 2x with load (BinomialHeap measured 0.91 s in an earlier run), so
  re-measure on the benchmark machine before tuning `args`.
- **Very slow variants:** Koka on Triples (~48 s), Ctak (~30 s), Generator (~27 s) and Fibc (~23 s), and SML/NJ on CFold
  (~23 s). With `runs = 10` plus warmup this makes these benchmarks take minutes. Lowering `args` would push the scc
  run under the target, so they were left as they are.
- **BinaryTrees:** the scc full run is slightly above the 2 s target. The args were kept because the next lower size, n = 17, gives the same stretch depth and halves the work.
- **ProductEarly:** Koka is much slower than the other languages here, several times the scc time, because of its effect handler overhead. That is expected and was left as is.
- **BankersQueue:** the checksum is a deviation from the spec's "print the sum", made to fix the review finding.
- **InsertionSort:** Rust is the slowest variant by a wide margin, though well within limits. It does about n^2/4 Rc allocations and frees with no in-place reuse, whereas Koka reuses cells in place.
- **Iterator:** Rust and Effekt run this extremely fast. The spec expected rustc and Effekt to reduce it to closed form and accepted that, but one reviewer's timing suggests Rust actually runs a tight loop at about 1 ns per element. Either way, those two variants measure little beyond loop overhead. Koka is the slowest here, because of its handler overhead.
- **RBTree:** the printed result is always ceil(n/10), whatever shape the tree has, so the output alone cannot catch a balancing bug. That is the same as in Koka's original. A Python reference confirmed the red-black invariants separately.
- **RBTreeCK:** RBTree.rs (Box) also unboxes and re-boxes untouched siblings through its node() helper. Since the tree is uniquely owned, no subtree is copied, but it does free and reallocate one box per level. RBTree.rs was left unchanged.
- **AVLTree:** scc's full run is near the top of the 0.5-2 s target (about 1.5-1.9 s measured), while the other languages take about 0.3-0.65 s.
- **SplayHeap:** the mod-2^31 LCG has full period, so the inputs contain no duplicates and the duplicate-keeping path (`x <= pivot`) is never exercised. Most other languages are slower than scc here (about 2.5-3.1 s, Koka 0.76 s).
- **RandomAccessList:** after consing 0..n-1, lookup(i) = n-1-i, so the result has a closed form. It is useful for checking, but compilers cannot exploit it.
- **Zipper:** the sum of node values equals the number of moves that land on a Node, so the result depends only on the sequence of focus depths. The walk stays near depth 18-19 of 20, so it is not degenerate.
- **CFold:** mk_expr builds only Add nodes, so the Mul paths never run (the same as the Koka original). reassoc produces a right spine about 2^n deep, so cfold, eval and Rust's recursive Rc drop recurse about 2M deep, which relies on the runner's large stack limit. SML/NJ is very slow here (about 23-35 s).
- **Huffman:** the largest possible symbol is 62, so symbol 63 never occurs even though the spec declares the alphabet as 0..63.
- **MergeSort:** the scc full run is near the lower end of the 0.5-2 s target.
- **QuickSort:** one review measured scc at 0.43 s, just under the 0.5 s lower bound of the target.
- **TreeSort:** the LCG input contains no duplicates, so the "duplicates go right" rule is never exercised (all variants implement it the same way). The tree depth at the full size is only 48.
- **Exp3:** Koka is much faster than the others (about 0.2 s) thanks to Perceus in-place reuse; this is normal Koka behaviour, not a deviation in the code.
- **Clausify:** the result has a closed form in n; the per-repetition variable keeps the work from being hoisted, and Rust's run time confirms it is not.
- **Knights:** the "DFS with backtracking" part of the spec is dead code at the benchmark sizes; only n = 3 and n = 4 backtrack, and both find no tour. Making the search backtrack and still find a tour would need a different start square or move order than the spec gives.
- **Ctak:** Koka and MLton are very slow on this benchmark (around 25-30 s on the full run versus under 1 s for scc and SML/NJ).
- **Fibc:** Koka (20-32 s) and MLton (about 10 s) are much slower than the other languages, because of how they implement control effects.
- **Takr:** Koka's main_loop has the same shape as tak.kk, so Koka may skip the unused result on non-final iterations, exactly as it can in Tak.
- **Lattice:** The scc full run takes about 2.3-2.7 s, slightly over the target, and cannot be tuned without changing the r7rs workload. The quick test (k = 1) barely exercises the lexicographic comparison; only the full run does.
- **Generator:** Koka takes about 30 s on the full run, much slower than the others but under the 60 s limit.
- **ParsingDollars:** The scc full run measured 0.44 s, just under the 0.5 s target; a slightly larger n (e.g. 6500) would bring it into range. MLton is extremely fast (about 0.03-0.1 s), most likely because whole-program optimisation turns the feeder into a tight loop; its output matches.
- **HandlerSieve:** Koka is the slowest (about 7-17 s depending on load), the cost of its nested handlers.
- **Triples:** Koka takes about 43 s on the full run because multi-shot resume is expensive there, which leaves little headroom under 60 s. Rust is much slower than the other compiled languages and uses far more stack, for the reason above.
- **Streams:** Decide whether the uncons encoding is acceptable; the alternative is to drop the Fun variant. A natural head/tail stream program in Fun has superlinear cost because codata is call-by-name without sharing. This is by design but may be worth noting for users of the language.
- **StateMonad:** Rust is several times slower than the other languages (about 4 s against under 1 s) because running the O(n) chain of boxed closures recurses deeply (Rust has no tail calls). Like Church, `main_loop` repeats the same computation without feeding in the iteration index.
- **ParserCombinators:** The `POk` field order in Koka works around a Koka compiler bug. It may be worth reporting upstream and reverting once fixed.
- **TreeFind:** The test args produce only 2 hits out of 50 queries, so the test exercises the escape path only lightly (still enough to catch a wrong escape).
- **Interp:** The scc full run is near the bottom of the 0.5-2 s target (about 0.55-0.65 s). One reviewer suggested raising n by 1 (about 0.9 s), which is optional.
- **Unify:** The checksum sums the sizes of the resolved unified terms rather than the size of the mgu itself (a deviation from the spec's wording that it explicitly allows). Rust is the slowest language (about 2.5-2.9 s) because of Rc allocation and reference counting.
- **Sudoku:** The relabelling repeats every 9 values of r, so at the full size repetitions 10 onward re-solve the puzzles of the first ones. All the work is still done, since nothing is memoized.
- **McCarthy91:** the spec text still says "sum over i in 0..n of mc91(i)". Please accept the deviation, or reword the description to "sum over i in [0, n) of mc91(i % 200)".
- **Hofstadter:** Koka is much faster than every other language, Rust included, and takes about the same time at n = 100 and n = 110, although the work roughly doubles. Its output is correct, and with iters = 1 there is no repeat loop to hoist. The likely cause is the C backend optimising the mutual recursion. Keep this in mind when comparing Koka on this benchmark.
- **Levenshtein:** Koka is the fastest language here, most likely because Perceus reuses the previous row's cells in place. That is general Koka behaviour, nothing in the source asks for it, but it affects what this benchmark measures for Koka.
- **FloydWarshall:** scc's full run was about 0.44-0.55 s in the reviews, at or just below the 0.5-2 s target. One reviewer suggested n of about 330 for more margin (optional).

## General gotchas

### Fun (`.sc`) and scc
- **Binary operators don't chain and have no precedence.** Each operand must be an atom, a call, or parenthesized:
  `a + b + c` is a parse error, write `a + (b + c)`.
- `if a OP b { .. } else { .. }`: exactly one comparison (`== != < <= > >=`). `else` is mandatory, there is no `else if`,
  and there is no `&&`/`||` (use nested ifs or a `data Bool` helper).
- Patterns are shallow only: no nested patterns, no `_` wildcard (binders must start lowercase). Deep matches like
  red-black `balance` become nested `.case`s.
- No global constants: use zero-argument functions.
- **scc's heap is fixed** (default 32 MiB, `--heap-size` in MiB, set via `heap_size` in `.args`). It does not grow:
  exceeding it segfaults (exit code -11). Allocation-heavy benchmarks set `heap_size`.

### Rust
- **Owned arguments live until the function returns.** A non-tail recursive call such as
  `sort_loop(xs, insert(x, &acc))` keeps the old `acc` alive during the whole recursion, because Rust has no tail
  calls and drops `acc` only at the end of the scope. This turned O(n) into O(n^2) memory in InsertionSort and kept all
  intermediate matrices or trees alive in FloydWarshall and Dijkstra. Fix: `drop(acc)` before the recursive call.
- **`Rc::unwrap_or_clone` on a shared subtree copies it.** In persistent structures (RBTreeCK keeps old trees alive),
  unwrapping siblings that the operation does not descend into makes shallow copies. Only unwrap the path you rebuild
  and share the rest with `Rc::clone`.
- **Closure representation:** `&dyn Fn` when a closure is only borrowed (Iterator), `Box<dyn Fn>` or `Box<dyn FnOnce>`
  when it has a single owner (HandlerSieve, ParsingDollars, StateMonad, ParserCombinators, Streams' thunks, Generator),
  and `Rc<dyn Fn>` only when it is really shared (Church, Nbe, Lattice, QueensCPS, Triples, Streams' functions), as in
  the existing suite, which uses `&dyn Fn` and `Box<dyn Fn>`.
- **CPS with `Rc<dyn Fn>` continuations grows the stack**: the continuation `Rc` has to be dropped after the call, so
  no call is a tail call (Triples). Args were chosen to keep the depth moderate.
- **rustc/LLVM hoists loop-invariant pure work.** ProductEarly originally ran in 0.00 s in Rust. Rule: the printed
  result depends on all the work, and repetition loops feed the loop counter into the computation. Iterator is still
  reduced to a closed form by rustc (and Effekt); that is accepted, because it is a faithful port.

### Other languages
- **Koka:** user functions named like std functions (`append`, `reverse`, `length`, `merge`, `insert`, ...) fail to
  resolve or clash, so helpers get distinct names (`append_list`, `heap_merge`). Koka also **cannot compile module
  names containing `_`**, which is why NoFib's `exp3_8` is called **Exp3** here.
- **Koka's compiler uses up to 16 parallel C compiles by default** and rebuilds its stdlib for every fresh build
  directory. With several builds in parallel this exhausted the memory of an ~8 GB WSL machine (and crashed WSL twice).
  The suite runner compiles sequentially with plain `-O2`, which is fine, but don't run several Koka builds at once on
  a small machine (`-j2` helps).
- Koka's multi-shot effect handlers are very slow in the backtracking benchmarks (Triples ~40 s, ProductEarly several
  seconds); this is the handler implementation, not a porting problem.
- **MLton + `SMLofNJ.Cont`:** callcc-based SML needs `$(SML_LIB)/basis/sml-nj.mlb` in the `.mlb`, as the existing
  `*Goto` benchmarks have.
- **Effekt** has no `%` operator: use `mod(a, b)`.
- Integer range: all values stay below 2^62, because OCaml and SML/NJ ints are 63-bit. Growing values are reduced
  mod 1000000007. Nothing uses `/` or `%` on negative numbers.

## Cross-language policy (decided with the user)
- Every language uses the **same algorithm and the same data structures** as the `.sc` version: lists stay lists,
  trees stay trees, and nothing is swapped for arrays. Idiomatic *local* mutation is fine where it doesn't change the
  algorithm, e.g. a Rust `for` loop building a list (as in the existing Divrec/EraseUnused), or `Vec` for n-ary nodes
  (as in Deriv).
- Control/continuation benchmarks use Fun `label`/`goto`, OCaml exceptions, SML `SMLofNJ.Cont`, Effekt effects with
  `try/with`, and Koka `ctl` effects. **Ctak, Fibc and TreeFind have no Rust version**, matching the existing `*Goto`
  benchmarks; ProductEarly uses `Result` + `?` in Rust.
- Effect-handler benchmarks (Iterator, Generator, ParsingDollars, HandlerSieve, Triples) use effect handlers in Effekt
  and Koka, and the same codata/CPS/closure structure in Fun, OCaml, SML and Rust.
- Shared conventions: LCG `x' = (x*1103515245 + 12345) % 2^31` with seed 42; checksum `acc = (acc*31 + x) % 1000000007`;
  the first arg is `iters`, and `main_loop` recomputes and prints on the last iteration. `args` are tuned so that scc
  takes about 0.5-2 s. Suite labels: `NoFib` for NoFib ports, `Folklore to Fact` for folklore and Gabriel/r7rs
  programs, `custom` otherwise.

## Per-benchmark notes

### BinaryTrees
The Benchmarks Game binary-trees program, with an integer result instead of text output: it allocates many complete binary trees and counts their nodes, while one long-lived tree stays alive. It stresses allocation and deallocation of short-lived tree nodes.
- **Args:** `args = ["1", "18"]`, `test_args = ["1", "6"]` (expected `4398`), `heap_size = 128` MiB, suite `custom`
- **Full run (s, final check):** scc 1.94, Rust 3.65, OCaml 0.76, Effekt 3.33, MLton 0.97, SML/NJ 0.97, Koka 0.87 - all print 68332206
- **Implementation:** an immutable Leaf/Node tree with make(0) = Node(Leaf, Leaf) and check counting Nodes. The result is the stretch tree make(max_depth+1), plus 2^(max_depth-d+4) iterations of check(make(d)) for d = 4, 6, ..., max_depth, plus check(long_lived). long_lived is built before the depth loop and checked after it. All languages share the same function structure (make, check, pow2, loop_iters, loop_depths, run).
- **Design decisions:** Rust uses Box, because each tree has a single owner. check takes the tree by value and frees it as it goes. heap_size = 128 holds the stretch tree of about 2^20 nodes. The loop body check(make(d)) is loop-invariant, as in the original. No compiler hoists it.
- **Review:** Both reviewers found no issues.
- **Open points:** the scc full run is slightly above the 2 s target. The args were kept because the next lower size, n = 17, gives the same stretch depth and halves the work.

### ProductEarly
effect-handlers-bench product_early: it repeatedly multiplies a fixed list of 1001 numbers that ends in 0, and aborts as soon as it meets the 0. It stresses non-local early exit from a non-tail recursion.
- **Args:** `args = ["1", "200000"]`, `test_args = ["1", "10"]` (expected `55`), suite `custom`
- **Full run (s, final check):** scc 1.19, Rust 0.86, OCaml 0.43, Effekt 1.28, MLton 1.07, SML/NJ 0.54, Koka 5.44 - all print 20000100000
- **Implementation:** xs = [1000, 999, ..., 0] is built once as an immutable linked list. product is non-tail recursive and aborts with the value i when it meets 0, and the loop sums run_product(xs, i) for i = n down to 1. Control idiom: Fun label/goto, OCaml exception plus try, SML SMLofNJ.Cont callcc/throw (sml-nj.mlb in the .mlb), Effekt effect with try/with, Koka `ctl` handler, Rust Result plus `?`.
- **Design decisions:** the original aborts with a constant. Aborting with i keeps the loop body from being loop-invariant, so it cannot be hoisted. The abort happens before any multiplication, so nothing can overflow. Rust borrows an Rc list and never clones it.
- **Review:** Both reviewers found no issues.
- **Open points:** Koka is much slower than the other languages here, several times the scc time, because of its effect handler overhead. That is expected and was left as is.

### Church
Church numerals with addition and multiplication, folklore. For each i it builds the numeral for i, computes i*i + i with Church arithmetic and converts back. It stresses higher-order functions and closure allocation and calls.
- **Args:** `args = ["1", "800"]`, `test_args = ["1", "10"]` (expected `440`), suite `custom`
- **Full run (s, final check):** scc 1.39, Rust 1.39, OCaml 0.75, Effekt 1.59, MLton 0.87, SML/NJ 1.39, Koka 1.29 - all print 171307200
- **Implementation:** Fun uses codata Church { iter(f, x) } with zero, succ, add, mul, from_int and to_int. The loop runs i = n down to 1 and sums to_int(add(mul(c, c), c)) with c = from_int(i). The other languages use closures: Rust Rc<dyn Fn>, OCaml and SML curried closures, Effekt boxed functions (`box ... at {}`), Koka function aliases with the div effect.
- **Design decisions:** mul creates one new inner closure per iter call in every language. In Rust, the clone calls are only reference count increments.
- **Review:** Both reviewers found no issues.

### BankersQueue
Okasaki's banker's queue with a strict rebuild: a front and a rear list with their lengths, where the front is rebuilt when the rear gets longer. It stresses list allocation (append, reverse) under a push/pop workload.
- **Args:** `args = ["1", "4000000"]`, `test_args = ["1", "10"]` (expected `406930151`), `heap_size = 512` MiB, suite `custom`
- **Full run (s, final check):** scc 0.75, Rust 2.99, OCaml 1.71, Effekt 1.50, MLton 1.07, SML/NJ 5.47, Koka 0.43 - all print 969071522
- **Implementation:** the queue is (front, |front|, rear, |rear|). When |rear| > |front|, the front becomes front ++ reverse(rear), using a non-tail-recursive append and an accumulator reverse. For i = 1..n the workload pushes i and i+1 and pops one element, then it drains the rest of the queue. Popped values feed a checksum.
- **Design decisions:** the spec asked for a plain sum. The result is now the order-dependent checksum acc = (acc*31 + x) mod 1000000007, so FIFO order is checked as well (see Review). Effekt uses mod() because it has no `%` operator. Koka names its append `append_list` to avoid a clash with the standard library. Rust uses Rc lists with Rc::unwrap_or_clone, as in Merge.rs. The queue is used linearly, so no list is ever deep-copied. Rust's pop on an empty queue returns a fresh empty queue, not the original one. That branch is never reached. heap_size = 512, because the queue grows to millions of cells at the full size.
- **Review:**
  - [minor] The printed sum did not depend on pop order, so a stack or a queue that pops from the wrong end would print the same value -> fixed: both summation sites in all 7 variants now use the order-dependent checksum, and expected was updated.
- **Open points:** the checksum is a deviation from the spec's "print the sum", made to fix the review finding.

### Collatz
The longest Collatz chain for a start value below n, folklore. Chain lengths come from plain recursion without memoization. It stresses integer arithmetic and shallow non-tail recursion, and allocates nothing.
- **Args:** `args = ["1", "500000"]`, `test_args = ["1", "100"]` (expected `97119`), suite `Folklore to Fact`
- **Full run (s, final check):** scc 1.39, Rust 0.22, OCaml 0.43, Effekt 0.43, MLton 0.96, SML/NJ 0.43, Koka 1.41 - all print 410011449
- **Implementation:** chain_length counts every term, including the start and the final 1 (len(1) = 1). search covers starts 1..n-1 and only replaces the best on a strictly longer chain, so the smallest start wins ties. It prints start*1000 + length. The longest chain is under 1000, so the encoding is unambiguous.
- **Design decisions:** Effekt uses mod(n, 2), Koka int64 `%`, SML div/mod. All of these only see positive values, so their behaviour is identical. Chain values reach about 2^34.5, which fits the 63-bit ints in OCaml and SML.
- **Review:** Both reviewers found no issues.

### InsertionSort
Insertion sort of n pseudo-random values on immutable lists, folklore. It does O(n^2) work and stresses allocation of short-lived list prefixes.
- **Args:** `args = ["1", "20000"]`, `test_args = ["1", "10"]` (expected `323370260`), suite `Folklore to Fact`
- **Full run (s, final check):** scc 1.82, Rust 7.51, OCaml 1.37, Effekt 4.29, MLton 0.98, SML/NJ 1.27, Koka 0.74 - all print 448025158
- **Implementation:** n values come from the suite's standard LCG with seed 42. sort_loop inserts each one into a sorted accumulator with a non-tail-recursive insert, which places x before the first y with x <= y. The result is the standard checksum of the sorted list. All languages use immutable linked lists. Rust uses Rc lists.
- **Design decisions:** Rust's sort_loop explicitly drops the old accumulator before it recurses, and insert shares the tail Rc instead of copying the head node. This keeps the code structurally the same as the .sc version and avoids a while loop.
- **Review:**
  - [blocker] Rust kept every intermediate accumulator alive until the recursion unwound (O(n^2) memory), and the full run was killed for exceeding the memory limit -> fixed: `drop(acc)` before the recursive call.
  - [blocker] Same root cause, reported by the second reviewer -> fixed by the same change. The minor point about copying the head node into a new Rc was also fixed.
- **Open points:** Rust is the slowest variant by a wide margin, though well within limits. It does about n^2/4 Rc allocations and frees with no in-place reuse, whereas Koka reuses cells in place.

### Iterator
effect-handlers-bench iterator: range(0, n) emits every number in the range and the consumer sums them. It stresses calls to an internal iterator's consumer, or to an effect handler that resumes immediately.
- **Args:** `args = ["1", "100000000"]`, `test_args = ["1", "10"]` (expected `55`), suite `custom`
- **Full run (s, final check):** scc 0.53, Rust 0.11, OCaml 0.21, Effekt 0.11, MLton 0.11, SML/NJ 0.11, Koka 1.70 - all print 5000000050000000
- **Implementation:** Fun uses a codata Consumer { emit(x, acc) } as an internal iterator that threads the accumulator. OCaml, SML and Rust use the same callback structure (curried closures in OCaml and SML, a borrowed `&dyn Fn` in Rust). Effekt uses an `emit` effect with try/with, adding into a local var and resuming. Koka uses an `emit` effect with a tail-resumptive `fun` handler and a local var.
- **Design decisions:** the spec prescribes the split between consumer callbacks (Fun/OCaml/SML/Rust) and real effect handlers (Effekt/Koka). The result is n(n+1)/2, which stays far below 2^62.
- **Review:** Both reviewers found no issues.
- **Open points:** Rust and Effekt run this extremely fast. The spec expected rustc and Effekt to reduce it to closed form and accepted that, but one reviewer's timing suggests Rust actually runs a tight loop at about 1 ns per element. Either way, those two variants measure little beyond loop overhead. Koka is the slowest here, because of its handler overhead.

### Partitions
The number of integer partitions p(n), computed by naive recursion, folklore. It stresses non-tail calls and integer arithmetic, and allocates nothing.
- **Args:** `args = ["1", "80"]`, `test_args = ["1", "20"]` (expected `627`), suite `Folklore to Fact`
- **Full run (s, final check):** scc 0.96, Rust 0.32, OCaml 0.74, Effekt 1.59, MLton 0.74, SML/NJ 0.74, Koka 0.32 - all print 15796476
- **Implementation:** p(n, k) = p(n-k, k) + p(n, k-1), with the base cases in this order: n == 0 gives 1, n < 0 gives 0, k == 0 gives 0. It prints p(n, n). The function is the same in every language, with the same case order and call order.
- **Design decisions:** n was lowered from 83 to 80 (about 253M instead of 379M calls), because the scc full run was over the 2 s target.
- **Review:** Both reviewers found no issues.

### Pascal
Rows 0..n of Pascal's triangle as linked lists, with entries mod 1000000007, folklore. Each row is built from the previous one. It stresses list allocation and traversal.
- **Args:** `args = ["1", "5000"]`, `test_args = ["1", "10"]` (expected `250540724`), suite `Folklore to Fact`
- **Full run (s, final check):** scc 0.75, Rust 1.05, OCaml 0.32, Effekt 1.28, MLton 0.54, SML/NJ 0.43, Koka 0.53 - all print 249678353
- **Implementation:** the next row is zip_add(Cons(0, row), append_zero(row)), with every entry reduced mod 1000000007 when it is created. The result is the sum over rows 0..n of the standard checksum of each row, mod 1000000007. All languages use immutable linked lists. Rust uses Rc lists: it moves the row into Cons(0, row) and borrows it for append_zero, without copying the list.
- **Design decisions:** all operands of `%` are non-negative, so the languages' different mod semantics never matter. Only about two rows are alive at a time, so no heap_size is needed.
- **Review:** Both reviewers found no issues.

### RBTree
The red-black tree insertion benchmark from Koka/Perceus: it inserts n keys into a functional red-black tree and counts the True values with an in-order fold. It stresses allocation and pattern matching in rebalancing.
- **Args:** `args = ["1", "750000"]`, `test_args = ["1", "1000"]` (expected `100`), `heap_size = 128` MiB, suite `custom`
- **Full run (s, final check):** scc 0.85, Rust 1.30, OCaml 0.32, Effekt 1.18, MLton 1.17, SML/NJ 0.43, Koka 0.21 - all print 75000
- **Implementation:** Node(color, left, key, value: Bool, right) with Koka's ins, balance-left, balance-right and set-black. Keys are inserted from n-1 down to 0 with value (k % 10 == 0). insert always recolours the root black (`set-black(ins(t, k, v))`), as in Koka's `test/bench/koka/rbtree.kk`. The result comes from an in-order count with an accumulator.
- **Design decisions:** Fun has only shallow patterns, so Koka's nested patterns in balance-left and balance-right are split into helpers balance_left2 and balance_right2, which check the cases in the same order. OCaml, SML, Effekt and Koka copy the nested patterns directly. Rust uses a tuple match and Box, because each tree has a single owner. Koka's closure-based fold is replaced by a specialised count in every language. The args were lowered from n = 1000000 to 750000 to bring scc into the target range. heap_size = 128, because about 750k live 5-field nodes do not fit the default heap.
- **Review:**
  - [minor] insert calls set_black unconditionally, while (the reviewer claimed) Koka's insert only does so when the root is red -> first "fixed" by adding an is_red check, then reverted after checking the actual Koka source, which calls `set-black` unconditionally (the conditional version is Lean's rbmap). The result is the same either way.
  - The second reviewer found no issues.
- **Open points:** the printed result is always ceil(n/10), whatever shape the tree has, so the output alone cannot catch a balancing bug. That is the same as in Koka's original. A Python reference confirmed the red-black invariants separately.

### RBTreeCK
The Koka/Perceus rbtree-ck benchmark: red-black tree insertion as in RBTree, but every fifth intermediate tree is kept in a list, so many persistent versions are alive at once. It stresses allocation and memory management under structural sharing, where trees cannot be updated in place.
- **Args:** `args = ["1", "500000"]`, `test_args = ["1", "1000"]` (expected `400`), `heap_size = 512` MiB, suite `custom`
- **Full run (s, final check):** scc 0.86, Rust 0.96, OCaml 0.43, Effekt 1.16, MLton 0.97, SML/NJ 3.52, Koka 0.32 - all print 200000
- **Implementation:** RBTree's tree, insertion and balance code unchanged. Keys n-1 down to 0 are inserted, and whenever k%5==0 the current tree is consed onto a list of saved trees. As in Koka, the result list is Cons(final, saved), and the program computes count(final) + length(saved) + count(head saved).
- **Design decisions:** Rust uses Rc children instead of RBTree's Box, because saved versions share subtrees. Only the child the insertion descends into goes through Rc::unwrap_or_clone; untouched siblings are passed on as Rc. heap_size = 512, because about 100k saved versions stay alive (smaller values were not tried).
- **Review:**
  - [minor] Rust unwrapped and re-wrapped untouched siblings in ins/balance_left/balance_right, which shallow-copied every shared sibling along the insertion path (no other language does this) -> fixed: the untouched side stays an Rc, and the balance functions match on references and clone only the fields they rebuild. Rust's full run dropped from about 1.8 s to about 1.0 s.
- **Open points:** RBTree.rs (Box) also unboxes and re-boxes untouched siblings through its node() helper. Since the tree is uniquely owned, no subtree is copied, but it does free and reallocate one box per level. RBTree.rs was left unchanged.

### AVLTree
A persistent AVL tree (folklore), with nodes that store their height: insert n LCG keys, then delete half of them again. It stresses allocation, pattern matching and path copying, for both insertion and deletion with rebalancing.
- **Args:** `args = ["1", "200000"]`, `test_args = ["1", "1000"]` (expected `49911`), suite `custom`
- **Full run (s, final check):** scc 1.18, Rust 0.44, OCaml 0.55, Effekt 0.53, MLton 0.54, SML/NJ 0.53, Koka 0.33 - all print 8614820
- **Implementation:** immutable nodes (left, key, right, height) and a `balance` that does single and double rotations. Insert ignores duplicates. Delete replaces a removed node with its successor (min_key plus delete_min) and rebalances on the way up. Both passes regenerate the LCG sequence from seed 42 (key = state % 1000000). The result is size*100 + height.
- **Design decisions:** Rust uses Box, because the tree is uniquely owned and consumed and rebuilt, as in BinaryTrees.rs. Koka helpers are named max-int, tree-height and tree-size to avoid clashing with std. The default heap is enough.
- **Review:** Both reviewers found no issues.
- **Open points:** scc's full run is near the top of the 0.5-2 s target (about 1.5-1.9 s measured), while the other languages take about 0.3-0.65 s.

### SplayHeap
A heapsort with Okasaki's splay heap (PFDS 5.4). It stresses allocation and deep pattern matching (the zig-zig/zig-zag cases of partition).
- **Args:** `args = ["1", "800000"]`, `test_args = ["1", "1000"]` (expected `569520815`), `heap_size = 128` MiB, suite `custom`
- **Full run (s, final check):** scc 1.39, Rust 2.58, OCaml 2.36, Effekt 2.66, MLton 1.60, SML/NJ 2.77, Koka 0.64 - all print 959018183
- **Implementation:** partition, insert, findMin and deleteMin clause for clause as in the book. n LCG states (seed 42) are inserted one by one, then find_min/delete_min drain the heap into a sorted list, and the program prints the standard list checksum. Fun uses nested shallow cases where the book uses deep patterns.
- **Design decisions:** Rust uses Box for the heap (it is used strictly linearly) and Rc for the lists. The full size was lowered from 1000000 to 800000 to keep scc under 2 s. heap_size = 128, because the default heap segfaults at that size.
- **Review:** Both reviewers found no issues.
- **Open points:** the mod-2^31 LCG has full period, so the inputs contain no duplicates and the duplicate-keeping path (`x <= pivot`) is never exercised. Most other languages are slower than scc here (about 2.5-3.1 s, Koka 0.76 s).

### LeftistHeap
A heapsort with Okasaki's rank-based leftist heap (PFDS 3.1). It stresses allocation and recursion along the right spine during merge.
- **Args:** `args = ["1", "150000"]`, `test_args = ["1", "1000"]` (expected `569520815`), suite `custom`
- **Full run (s, final check):** scc 0.76, Rust 0.43, OCaml 0.43, Effekt 0.32, MLton 0.32, SML/NJ 0.44, Koka 0.11 - all print 369957348
- **Implementation:** rank, make_t (the child with the higher rank goes left), merge with `<=`, insert, find_min and delete_min as in the book. The heap is built by inserting n LCG states (seed 42) one by one and drained into a sorted list, and the program prints the standard checksum.
- **Design decisions:** Rust uses Box for the heap (it has a single owner) and Rc for the lists. Koka helpers are renamed (heap-rank, make-t, find-min, delete-min). The full size was lowered from 1000000 (scc took 18 s) to 150000, and the heap_size = 128 of the draft was removed because the default heap is enough at that size.
- **Review:** Both reviewers found no issues.

### BinomialHeap
A heapsort with Okasaki's binomial heap (PFDS 3.2). It stresses allocation and list manipulation of rank-ordered tree lists.
- **Args:** `args = ["1", "130000"]`, `test_args = ["1", "1000"]` (expected `569520815`), suite `custom`
- **Full run (s, final check):** scc 0.44, Rust 0.44, OCaml 0.64, Effekt 0.53, MLton 0.32, SML/NJ 0.32, Koka 0.21 - all print 529529651
- **Implementation:** a list of rank-ordered trees Node(rank, elem, children), with link, ins_tree, three-way merge and remove_min_tree (the unchanged tail is shared). find_min goes through remove_min_tree, and delete_min is merge(rev children, rest). The heap is built by repeated insert over n LCG states (seed 42) and drained with find_min/delete_min, so remove_min_tree runs twice per step in every language. The program prints the standard checksum.
- **Design decisions:** Rust uses Rc lists and shares the tail in remove_min_tree, as the book does. In a few branches (ins_tree, merge) it rebuilds a Cons cell where the other languages reuse it, the same move-semantics pattern as Merge.rs. The full size was lowered from 1000000 (scc took 7 s) and runs on the default heap.
- **Review:**
  - [minor] scc's full run (0.44 s) was below the 0.5-2 s target -> fixed: full-run n raised from 100000 to 130000 (scc about 0.9 s, still on the default heap).

### PairingHeap
A heapsort with Okasaki's pairing heap (PFDS 5.5, two-pass mergePairs). It stresses allocation and recursion over long child lists.
- **Args:** `args = ["1", "300000"]`, `test_args = ["1", "1000"]` (expected `569520815`), `heap_size = 128` MiB, suite `custom`
- **Full run (s, final check):** scc 0.74, Rust 0.75, OCaml 1.70, Effekt 1.00, MLton 0.54, SML/NJ 0.75, Koka 0.42 - all print 529687870
- **Implementation:** a heap is a root plus an immutable list of child heaps. merge conses the heap with the larger root onto the other's child list. merge_pairs is merge(merge(h1, h2), merge_pairs(rest)), and delete_min applies it to the children. The heap is built by inserting n LCG states (seed 42) and drained into a list, and the program prints the standard checksum.
- **Design decisions:** Rust needed indirection for the recursive type: `T(i64, Rc<List<Heap>>)` with Rc::unwrap_or_clone in delete_min, the same pattern as BinomialHeap.rs. Because the heap is uniquely owned, unwrap_or_clone never actually clones. The full size was lowered from 1000000 (scc took 4.5 s). heap_size = 128, because the default heap segfaults at that size.
- **Review:** Both reviewers found no issues.

### RandomAccessList
Okasaki's skew binary random-access list (PFDS 9.3.1): cons n elements, then update every index based on its current value and sum all lookups. It stresses allocation, path copying on updates and integer arithmetic for indexing.
- **Args:** `args = ["1", "1000000"]`, `test_args = ["1", "1000"]` (expected `1498500`), `heap_size = 128` MiB, suite `custom`
- **Full run (s, final check):** scc 1.06, Rust 0.85, OCaml 0.42, Effekt 1.06, MLton 0.85, SML/NJ 0.64, Koka 0.98 - all print 998489507
- **Implementation:** RList = RNil | RCons(w, tree, rest) with complete binary trees Leaf(x) | Node(x, t1, t2). Cons merges the first two trees when their sizes match. Lookup and update skip whole trees by size and index into a tree by splitting at w/2. Updates copy one path and share the rest.
- **Design decisions:** out-of-range lookups (a Leaf with a nonzero index, an empty list) return 0 or the unchanged tree instead of raising an error as in Okasaki. The benchmark never reaches them. Rust uses Rc for trees and lists, and writes the build, update and sum drivers as `for` loops with local mutation. heap_size = 128, because about 1e6 tree nodes plus the path copies do not fit the default heap.
- **Review:** Both reviewers found no issues.
- **Open points:** after consing 0..n-1, lookup(i) = n-1-i, so the result has a closed form. It is useful for checking, but compilers cannot exploit it.

### Zipper
A purely functional binary-tree zipper (Huet, folklore) doing a pseudo-random walk over a complete tree and incrementing the nodes it visits. It stresses allocation of short-lived context frames and constructor matching.
- **Args:** `args = ["1", "20", "20000000"]`, `test_args = ["1", "4", "100"]` (expected `120`), `heap_size = 128` MiB, suite `custom`
- **Full run (s, final check):** scc 1.30, Rust 0.65, OCaml 0.54, Effekt 0.85, MLton 1.06, SML/NJ 0.54, Koka 0.74 - all print 25000828
- **Implementation:** Tree = Leaf | Node(l, v, r) and Ctx = Top | L(c, v, r) | R(l, v, c), with a complete tree of depth d and values 0. Each step computes y = lcg(x) (seed 42). If y%3==0, or if the focus is a Leaf, the walk goes up (at Top it stays put, and that step is not counted as an up), otherwise 1 goes left and 2 goes right. After each move the focus is incremented if it is a Node. The result is the sum of node values after zipping to the root, plus the number of real up moves. The functional versions use mutually tail-recursive walk/go_up. Rust uses one loop with local mutation.
- **Design decisions:** Rust uses Box for tree and context, since the zipper is uniquely owned and never cloned. heap_size = 128.
- **Review:** Both reviewers found no issues.
- **Open points:** the sum of node values equals the number of moves that land on a Node, so the result depends only on the sequence of focus depths. The walk stays near depth 18-19 of 20, so it is not degenerate.

### CFold
The Koka/Perceus cfold benchmark: build a large expression tree, reassociate it into a right spine, constant-fold it and evaluate it. It stresses allocation, pattern matching on nested constructors and very deep non-tail recursion.
- **Args:** `args = ["1", "21"]`, `test_args = ["1", "10"]` (expected `2386`), `heap_size = 256` MiB, suite `custom`
- **Full run (s, final check):** scc 0.96, Rust 1.92, OCaml 1.62, Effekt 1.59, MLton 0.96, SML/NJ 23.10, Koka 0.54 - all print 7063892
- **Implementation:** Expr = Var | Val | Add | Mul with mk_expr, append_add/append_mul, reassoc, cfold and eval (Var evaluates to 0) as in Koka. The folding rules are tried in Koka's order: Val+Val, then Val+Add(Val b, f), then Val+Add(f, Val b), and the same for Mul. Fun has only shallow patterns, so cfold is split into helpers (fold_add_val, fold_add_right, fold_mul_val, fold_mul_right).
- **Design decisions:** the draft had the two Val+Add (and Val+Mul) rules swapped, so they were reordered to Koka's order in all languages (as one reviewer showed, the two orders cannot produce different trees anyway). Rust uses Rc<Expr> and its eval takes &Expr. Effekt uses its own name instead of the builtin `max`. Koka uses int64 as in binarytrees.kk. heap_size = 256, because scc crashes with 64 or 128 MiB.
- **Review:**
  - [minor] The benchmark notes pointed to a reference script in a temporary directory that does not exist -> fixed: the check is now described in a reproducible way. Since cfold and reassoc preserve the value, the result equals the sum of the Val leaves, s(0,v) = v and s(n,v) = s(n-1,v+1) + s(n-1,max(v-1,0)).
- **Open points:** mk_expr builds only Add nodes, so the Mul paths never run (the same as the Koka original). reassoc produces a right spine about 2^n deep, so cfold, eval and Rust's recursive Rc drop recurse about 2M deep, which relies on the runner's large stack limit. SML/NJ is very slow here (about 23-35 s).

### Huffman
Huffman coding of a skewed pseudo-random symbol stream (folklore): count frequencies, build the tree, encode everything into one bit list and decode it back. It stresses list processing, allocation of long lists and tree traversal.
- **Args:** `args = ["1", "1000000"]`, `test_args = ["1", "200"]` (expected `912702568`), `heap_size = 512` MiB, suite `custom`
- **Full run (s, final check):** scc 0.86, Rust 1.40, OCaml 0.75, Effekt 1.18, MLton 0.75, SML/NJ 4.46, Koka 0.54 - all print 129964333
- **Implementation:** symbols are sym_of(x) = ((x/65536 % 64) * (x/4194304 % 64)) / 64 on LCG states (seed 42), so small symbols are much more common. Frequencies are kept in a 64-element list with one increment pass per symbol. The priority queue is a sorted list (PQueue), and a new entry goes after existing entries of equal weight, so ties are broken in a fixed order. The code table is a list of (symbol, bits) searched linearly. Encoding walks the reversed symbol list and prepends each code with append (linear, no quadratic append). Decoding walks the tree with an accumulator. The result is (bit count + checksum(decoded)) mod 1000000007. Rust uses Rc lists and trees and writes the linear passes as while-let loops.
- **Design decisions:** an ensure_node step after build_tree turns a lone leaf into a two-leaf node, so that inputs with zero or one distinct symbol decode correctly. heap_size = 512, for the roughly 5.4M bit-list cells (smaller values were not tried).
- **Review:**
  - [minor] decode looped forever, allocating without bound, when the tree was a single leaf (n=0 or only one distinct symbol), in all languages -> fixed: ensure_node added in all 7 languages. It changes nothing for trees with 2 or more symbols, and n=0 and n=1 were tested in all languages.
- **Open points:** the largest possible symbol is 62, so symbol 63 never occurs even though the spec declares the alphabet as 0..63.

### MergeSort
Top-down merge sort of a list of LCG values, with the standard checksum over the sorted list (folklore). It stresses allocation of short-lived list cells and non-tail recursion.
- **Args:** `args = ["1", "200000"]`, `test_args = ["1", "10"]` (expected `323370260`), `heap_size = 64` MiB, suite `Folklore to Fact`
- **Full run (s, final check):** scc 0.54, Rust 0.53, OCaml 0.22, Effekt 0.64, MLton 0.22, SML/NJ 0.32, Koka 0.11 - all print 999985804
- **Implementation:** immutable linked lists; `split` alternates elements into two accumulators (`split(xs, b, Cons(x, a))`), `merge` is non-tail-recursive and stable (`x1 <= x2`), and the rest of a list is shared once the other side is empty. Fun returns the halves in `data Pair`, Effekt in a tuple.
- **Design decisions:** Rust uses an `Rc` list (as in Merge.rs), and its `split` is a local `while let` loop equivalent to the accumulator recursion (allowed local mutation). Koka renames `split` to `split_alt` to avoid a clash with std. `heap_size = 64`. The size was lowered from 300000 to 200000 because scc took 2.28 s at 300000 (much more than the size ratio suggests, probably GC pressure near the 64 MiB heap) and about 0.57 s at 200000.
- **Review:** Both reviewers found no issues.
- **Open points:** the scc full run is near the lower end of the 0.5-2 s target.

### QuickSort
Functional quicksort of a list of LCG values (first element as pivot, partition into `< p` and `>= p`, then append), with the standard checksum (folklore). It stresses list allocation, append and non-tail recursion.
- **Args:** `args = ["1", "300000"]`, `test_args = ["1", "10"]` (expected `323370260`), `heap_size = 64` MiB, suite `Folklore to Fact`
- **Full run (s, final check):** scc 0.43, Rust 0.86, OCaml 0.32, Effekt 0.76, MLton 0.32, SML/NJ 0.44, Koka 0.22 - all print 529687870
- **Implementation:** immutable linked lists; `partition` prepends to two accumulator lists, the result is `append(qs(lo), Cons(p, qs(hi)))`. Fun returns the partition in `data Pair`.
- **Design decisions:** Rust uses an `Rc` list; its partition is a local `while let` loop that prepends in the same order as the recursive version (allowed local mutation), and `append` copies only the first list, as elsewhere. Koka renames the helper to `partition_list` to avoid a clash with std. `heap_size = 64`. The random input gives roughly logarithmic recursion depth; the generated values contain no duplicates.
- **Review:** Both reviewers found no issues.
- **Open points:** one review measured scc at 0.43 s, just under the 0.5 s lower bound of the target.

### TreeSort
Inserts LCG values (generated as in InsertionSort) into an unbalanced persistent binary search tree, flattens it in order with an accumulator and prints the standard checksum (folklore). It stresses path-copying tree allocation and recursion.
- **Args:** `args = ["1", "600000"]`, `test_args = ["1", "100"]` (expected `381530196`), `heap_size = 64` MiB, suite `Folklore to Fact`
- **Full run (s, final check):** scc 0.85, Rust 1.61, OCaml 1.17, Effekt 1.71, MLton 0.96, SML/NJ 1.83, Koka 0.43 - all print 20452626
- **Implementation:** `x < y` goes left, everything else (duplicates included) goes right; `flatten(l, Cons(y, flatten(r, acc)))`; immutable lists for input and output.
- **Design decisions:** Rust uses `Box` for the tree (each tree has one owner and `insert` consumes it, re-boxing one node per level, which matches the path copying of the GC'd languages) and `Rc` for the lists. `heap_size = 64` (three structures of the full size are live). The SML entry function is named `run_bench`.
- **Review:** Both reviewers found no issues.
- **Open points:** the LCG input contains no duplicates, so the "duplicates go right" rule is never exercised (all variants implement it the same way). The tree depth at the full size is only 48.

### Exp3
NoFib imaginary/exp3_8: computes 3^n on Peano naturals and converts the result back to an integer. It stresses allocation of many small constructor cells and deep non-tail recursion.
- **Args:** `args = ["1", "9"]`, `test_args = ["1", "5"]` (expected `243`), suite `NoFib`
- **Full run (s, final check):** scc 0.64, Rust 1.60, OCaml 0.32, Effekt 1.71, MLton 0.53, SML/NJ 0.75, Koka 0.11 - all print 19683
- **Implementation:** `Z | S(Nat)` with the NoFib equations: `plus` recurses on its first argument, `mul` on its second (`x * S y = x*y + x`, which passes the growing product as `plus`'s first argument and makes it quadratic as in NoFib), `exp` with `x ^ S y = x * x^y`; `from_int` returns `Z` for `i < 1`.
- **Design decisions:** Rust uses `Rc<Nat>`; `plus` takes its first argument with `Rc::unwrap_or_clone` (a move, since the `mul` result is uniquely owned), and `mul`/`exp` borrow their arguments, so sharing matches the functional versions. No `heap_size` is needed, since the largest number has only 3^9 nodes.
- **Review:** Both reviewers found no issues.
- **Open points:** Koka is much faster than the others (about 0.2 s) thanks to Perceus in-place reuse; this is normal Koka behaviour, not a deviation in the code.

### SumEuler
NoFib parallel/sumeuler, run sequentially: sums Euler's totient over `[1..n]`, where `euler(n)` counts the numbers in `[1..n-1]` relatively prime to `n` (Euclid's gcd with `%`). It stresses higher-order list functions, closures and integer arithmetic.
- **Args:** `args = ["1", "3500"]`, `test_args = ["1", "100"]` (expected `3043`), suite `NoFib`
- **Full run (s, final check):** scc 0.85, Rust 0.75, OCaml 0.75, Effekt 0.75, MLton 0.64, SML/NJ 0.85, Koka 0.64 - all print 3724311
- **Implementation:** `from_to`, `map_list`, `filter_list`, `length_list`, `sum_list` on immutable lists, all non-tail-recursive; `relprime(n)` is passed to `filter` as a closure (codata `Pred` returning `data Bool` in Fun, `&impl Fn` with an `Rc` list in Rust, block parameters in Effekt).
- **Design decisions:** `euler(1) = 0` as in NoFib, so the result is the sum of phi(1..n) minus 1. No fusion or accumulators in any language. No `heap_size` needed.
- **Review:** Both reviewers found no issues.

### Coins
NoFib parallel/coins, sequential counting version of `pay`: counts the ways to pay a value with a limited supply of coins `[(250,55),(100,88),(25,88),(10,99),(5,122),(1,177)]`. It stresses a large, tree-shaped non-tail recursion with small allocations (about 94 million calls at the full size).
- **Args:** `args = ["1", "900"]`, `test_args = ["1", "200"]` (expected `1697`), suite `NoFib`
- **Full run (s, final check):** scc 0.76, Rust 1.28, OCaml 0.32, Effekt 2.13, MLton 0.43, SML/NJ 0.64, Koka 0.96 - all print 237339
- **Implementation:** returns 1 when the value is 0 and 0 for an empty coin list, drops a coin bigger than the value, otherwise adds "use one coin" (putting `(c, q-1)` back, or dropping the coin when `q == 1`) and "skip the coin". The coin list is an immutable linked list of (value, quantity) pairs.
- **Design decisions:** Fun uses `data Coin { Coin(value, quantity) }` since it has no tuples. Rust uses an `Rc` list and shares tails with `Rc` clones; each step builds at most one new node in every language. No `heap_size` needed (recursion depth about 900, live list a few cells long).
- **Review:** Both reviewers found no issues.

### MatMult
Squares an n x n matrix stored as a list of row lists, using transpose and row-column dot products, and prints the sum of all product entries mod 1000000007. Modelled on NoFib's parallel matmult; it stresses list traversal and allocation of nested lists.
- **Args:** `args = ["1", "400"]`, `test_args = ["1", "20"]` (expected `19733184`), suite `NoFib`
- **Full run (s, final check):** scc 0.64, Rust 0.43, OCaml 0.22, Effekt 0.86, MLton 0.64, SML/NJ 0.87, Koka 0.43 - all print 827109596
- **Implementation:** `transpose` via heads/tails, product built by `mult_rows`/`mult_row`/`dot` (the structure of Haskell's transpose and zipWith-sum), running sum reduced mod 1000000007 at each step.
- **Design decisions:** entries use the spec's LCG option, `A(i,j) = lcg(i*n + j) % 100` (values 0..99), instead of `(i*n + j) % 10`. Dot products are not reduced modulo, since their bound (n*99*99, about 3.9e6 at the full size) is far below 2^62. Rust uses `Rc` lists; `tails` shares row suffixes with `Rc` clones like the GC'd languages. No `heap_size` needed.
- **Review:** Both reviewers found no issues.

### Transclos
Port of NoFib's transclos: transitive closure of a sparse deterministic relation over `0..n-1`, computed by iterated relational composition with duplicate elimination to a fixpoint; prints the number of pairs. It stresses sorting, merging and scanning of integer lists.
- **Args:** `args = ["1", "300"]`, `test_args = ["1", "50"]` (expected `1169`), suite `NoFib`
- **Full run (s, final check):** scc 0.65, Rust 0.32, OCaml 0.43, Effekt 0.43, MLton 0.54, SML/NJ 0.64, Koka 0.64 - all print 12547
- **Implementation:** each `i` has the edge `i -> (i*i+1) % n`, even `i` also `i -> (i+1) % n`; pairs are encoded as `a*n + b`. `msort` is a take/drop merge sort whose merge (`union_list`) also removes duplicates. `compose(R, E)` scans the sorted edge list for successors of each `b` (stopping early since the list is sorted by source); `R' = union_list(R, msort(R;E))` until the length stops changing (sound since `R` is a subset of `R'`).
- **Design decisions:** the relation is a documented synthetic one, chosen so the fixpoint takes a non-trivial number of rounds (15 for the test size, 23 for the full size). Immutable lists everywhere, `Rc` lists in Rust. No `heap_size` needed.
- **Review:** Both reviewers found no issues.

### Clausify
NoFib spectral/clausify with integer variables: converts the NoFib formula `(a = a = a) = (a = a = a) = (a = a = a)` to clausal form, repeated n times with a different variable each time. It stresses pattern matching on trees, tree rewriting and sorted list insertion.
- **Args:** `args = ["1", "60"]`, `test_args = ["1", "3"]` (expected `9`), suite `NoFib`
- **Full run (s, final check):** scc 0.75, Rust 0.32, OCaml 0.22, Effekt 0.54, MLton 0.11, SML/NJ 0.32, Koka 0.22 - all print 1890
- **Implementation:** formula ADT `Sym | Not | Dis | Con | Imp | Eqv`; pipeline `elim`, `negin`, `disin` (the two distribution rules first, then the conjunct-retry case, in NoFib's order), `split` with an accumulator, `clause` with sorted deduplicated insertion, tautology removal, and `unicl` as a foldr with sorted deduplicated insertion of clauses (lexicographic order on the pair of lists, as Haskell's derived Ord).
- **Design decisions:** Fun has only shallow patterns, so the nested matches of `disin` are split into the helpers `disin_dis_left` and `disin_dis` (same rule order). `=` is read as right-associative, `a = (a = a)`, which matches NoFib's parser. The output is a checksum (per repetition: number of clauses plus the sum of all literal ids) instead of the plain clause count, which would just be n and would not depend on the per-repetition variable. Each repetition yields NoFib's single clause "a <=", so the result is `n + n(n+1)/2`. Rust uses `Rc` throughout and names its loop `run_loop`. The size was raised from 30 to 60 to bring scc from 0.48 s to about 1 s.
- **Review:** Both reviewers found no issues.
- **Open points:** the result has a closed form in n; the per-repetition variable keeps the work from being hoisted, and Rust's run time confirms it is not.

### Knights
Knight's tour on an n x n board from (1,1): depth-first search with Warnsdorff ordering and backtracking, the board kept as a list of visited squares; prints the standard checksum of `x*n + y` over the first tour found, 0 if none (custom benchmark). In practice it stresses list scanning and small allocations.
- **Args:** `args = ["6", "30"]`, `test_args = ["1", "8"]` (expected `191477178`), suite `custom`
- **Full run (s, final check):** scc 0.64, Rust 0.22, OCaml 0.43, Effekt 0.53, MLton 0.32, SML/NJ 0.21, Koka 0.33 - all print 767292173
- **Implementation:** fixed 8-move list; `candidates` filters by `on_board` and a linear `member` scan of the visited list; the degree is the length of the candidate list; Warnsdorff ordering is a stable insertion sort (`dh <= ds`) fed in move order, so ties keep move order; `try_moves` backtracks on `NoTour` (Option/maybe in the other languages); the reversed path is reversed back before the checksum.
- **Design decisions:** Rust uses `Rc` lists and shares tails with `Rc::clone`; `Pos` and `Scored` are `Copy`. OCaml and SML compile the move list as static data while the other languages allocate it per call, which is negligible next to the `member` scans. The full run repeats the tour several times; one reviewer confirmed that Rust and scc time grows with the iteration count, so nothing is hoisted.
- **Review:**
  - [minor] Backtracking never runs at the test or full size: with start (1,1) and this move order, Warnsdorff finds a tour without undoing a square for every n from 5 to 50, so the benchmark measures a greedy walk (about n^4 work from degree computations and member scans), and a bug in the backtracking code would go unnoticed -> left as is, since the spec fixes the start square and move order. Instead `try_moves`/`dfs` were checked by hand in all languages, and a one-off run with n = 4 (full backtracking, no tour, result 0) passed in all 7 languages. (Raised by both reviewers.)
  - [minor] The suite label "NoFib" claimed an origin the algorithm does not match (nofib spectral/knights uses a different search) -> fixed, relabelled to "custom".
- **Open points:** the "DFS with backtracking" part of the spec is dead code at the benchmark sizes; only n = 3 and n = 4 backtrack, and both find no tour. Making the search backtrack and still find a tour would need a different start square or move order than the spec gives.

### Ctak
The Gabriel/r7rs ctak benchmark: Takeuchi's function where every return goes through a captured continuation. It stresses first-class (escape) continuations: four continuation captures per recursive call and an escape at every base case.
- **Args:** `args = ["2500", "18", "12", "6"]`, `test_args = ["1", "9", "6", "3"]` (expected `6`), suite `Folklore to Fact`
- **Full run (s, final check):** scc 0.97, OCaml 0.97, Effekt 11.42, MLton 23.93, SML/NJ 0.74, Koka 29.67 - all print 7
- **Implementation:** tak with call/cc around each of the three inner calls and around the outer call, as in r7rs. Fun uses label/goto, OCaml an exception with nested try, SML `SMLofNJ.Cont` callcc/throw (the .mlb includes sml-nj.mlb), Effekt an effect with abortive try/with, and Koka a `ctl` effect with a handler helper that returns its argument (same style as TakGoto and AckGoto). There is no Rust variant.
- **Design decisions:** The exception and handler versions are equivalent to call/cc because each continuation is only ever invoked to return to its nearest enclosing capture. The outer capture in the recursive branch is what distinguishes Ctak from the existing TakGoto. The inputs are the classic r7rs values (18, 12, 6); only iters was tuned. Like TakGoto and AckGoto, the repetition loop does not feed the counter into the computation; with no Rust variant and pure control-effect work, timings scale with iters.
- **Review:** Both reviewers found no issues.
- **Open points:** Koka and MLton are very slow on this benchmark (around 25-30 s on the full run versus under 1 s for scc and SML/NJ).

### Fibc
The r7rs fibc benchmark: Fibonacci where addition is done by a counting loop that returns through a continuation, and each recursive call is wrapped in call/cc. It stresses escape continuations.
- **Args:** `args = ["30", "30"]`, `test_args = ["1", "10"]` (expected `55`), suite `Folklore to Fact`
- **Full run (s, final check):** scc 0.74, OCaml 0.64, Effekt 5.45, MLton 10.68, SML/NJ 0.64, Koka 22.99 - all print 832040
- **Implementation:** `addc(x, y, k)` counts y down while x goes up and jumps to k at y = 0; `fibc` has the base cases x = 0 and x - 1 = 0 and calls addc on two captured recursive calls. Same idioms as Ctak: Fun label/goto, OCaml exception plus try, SML `SMLofNJ.Cont` callcc/throw, Effekt effect plus try/with, Koka `ctl` effect. There is no Rust variant.
- **Design decisions:** In the handler versions the two addc arguments are each evaluated inside their own handler and addc runs outside them, so its escape reaches the handler around the same fibc call, i.e. exactly the continuation c. The top-level label plays the role of the original's identity continuation. As in Ctak, the repetition loop does not feed the counter into the computation; with no Rust variant there is no hoisting risk.
- **Review:** Both reviewers found no issues.
- **Open points:** Koka (20-32 s) and MLton (about 10 s) are much slower than the other languages, because of how they implement control effects.

### Takr
The r7rs/Gabriel takr benchmark: Takeuchi's function split over 100 mutually recursive copies tak0..tak99. It stresses code size and instruction-cache behaviour rather than computation, since every takK computes the same function as tak.
- **Args:** `args = ["3", "32", "16", "8"]`, `test_args = ["1", "14", "12", "8"]` (expected `9`), suite `Folklore to Fact`
- **Full run (s, final check):** scc 1.93, Rust 0.43, OCaml 0.44, Effekt 1.50, MLton 0.75, SML/NJ 0.75, Koka 0.22 - all print 9
- **Implementation:** `takK(x, y, z) = if y < x then tak_a(tak_b(x-1, y, z), tak_c(y-1, z, x), tak_d(z-1, x, y)) else z`, entry point tak0. All language files are produced by `Takr/takr_gen.py` (run it to regenerate them in place), so the call graph is identical in every language; only Takr.args is hand-written. main_loop and argument parsing are copied from Tak.
- **Design decisions:** The call-graph indices follow the original takr.scm: with j = K + 1, a = j, b = 37j, c = 11j, d = 17j (all mod 100), e.g. tak0 calls tak1(tak37, tak11, tak17). Rust marks every takK `#[inline(never)]` (with a comment at the top of the file) because rustc's MIR inliner fails with a query cycle error (E0391) on the 100-function mutual recursion; this did not change the Rust runtime measurably. The repetition loop does not feed the counter into the call (as in Tak), but runtimes scale with iters.
- **Review:**
  - [minor] The generated indices differed from the original r7rs takr call graph -> fixed: the generator now uses the original formula (verified against Gabriel's takr.sch as shipped with the Racket benchmarks) and all files were regenerated. The result does not depend on the call graph, so args and expected are unchanged.
- **Open points:** Koka's main_loop has the same shape as tak.kk, so Koka may skip the unused result on non-final iterations, exactly as it can in Tak.

### Diviter
The r7rs diviter benchmark: halve a list by taking every other element with an iterative accumulator loop. It is the companion of Divrec and stresses list allocation and traversal.
- **Args:** `args = ["1000", "20000"]`, `test_args = ["1", "10"]` (expected `5`), suite `Folklore to Fact`
- **Full run (s, final check):** scc 1.18, Rust 1.07, OCaml 0.33, Effekt 1.06, MLton 0.22, SML/NJ 0.43, Koka 0.22 - all print 10000
- **Implementation:** Mirrors Divrec line for line in all 7 languages (same create_n Unit list, len, args shape and output); only the recursive div2 is replaced by a tail-recursive `iter_div2(l, acc)` that conses every other element onto the accumulator and returns it at Nil. Rust uses the same Rc list with `Rc::unwrap_or_clone` as Divrec.
- **Design decisions:** Odd-length lists are handled exactly as in Divrec: Fun and Effekt return the accumulator, OCaml and SML raise, Rust panics, Koka throws; the args never produce an odd length. The repetition loop does not feed the counter into the computation, kept to stay identical to Divrec; Rust's full-run time shows the work is not hoisted.
- **Review:** Both reviewers found no issues.

### Lattice
The r7rs lattice benchmark: count the monotone maps between lattices built with a lexicographic-product construction. It stresses closures (lattice comparators), list building and filtering, and deep recursion over partial maps.
- **Args:** `args = ["1", "2"]`, `test_args = ["1", "1"]` (expected `5`), suite `Folklore to Fact`
- **Full run (s, final check):** scc 2.13, Rust 0.43, OCaml 0.43, Effekt 1.39, MLton 0.32, SML/NJ 0.65, Koka 1.19 - all print 120572
- **Implementation:** A faithful port of lexico (lex-fixed, lex-first), make-lattice (element list plus comparator closure), zulu-select, select-map, map-and, maps-1, maps-rest, maps and count-maps over immutable linked lists of ints. maps-rest is specialised into a list-building version (to-1 = the image list, to-collect = append) and a counting version (to-1 = 1, to-collect = sum). `reverse!` becomes a functional reverse loop. Rust uses Rc lists and `Rc<dyn Fn>` comparators (`&dyn Fn` for local predicates), Effekt boxed functions and block parameters.
- **Design decisions:** The base lattice is generalised to a k-element chain; k = 2 is the original low < high lattice. `run` returns the sum of all five count-maps calls instead of only the last one, so no call is dead work; the last term is 120549, the original benchmark's output. Koka uses its own `lorder` type and the helper name `sum_list` to avoid clashes with the standard library, and writes the lambdas in maps_1 with braces because the inline form did not parse. The test case uses k = 1, where every count is 1, because k = 2 is too slow for a quick test.
- **Review:**
  - [minor] The scc full run is slightly above the 0.5-2 s target and the args cannot fix it -> left as is: iters is already 1, k = 2 is the original size (k = 3 explodes, k = 1 is trivial), and almost all time goes to the original r7rs count.
- **Open points:** The scc full run takes about 2.3-2.7 s, slightly over the target, and cannot be tuned without changing the r7rs workload. The quick test (k = 1) barely exercises the lexicographic comparison; only the full run does.

### Generator
The effect-handlers-bench generator benchmark: walk a complete binary tree in order with a generator and sum the yielded values in a consumer. It stresses one-shot resumptions (Effekt, Koka) or the equivalent external-iterator closures.
- **Args:** `args = ["1", "26"]`, `test_args = ["1", "10"]` (expected `2036`), suite `custom`
- **Full run (s, final check):** scc 0.96, Rust 2.61*, OCaml 0.75, Effekt 3.74, MLton 0.54, SML/NJ 0.54, Koka 27.14 - all print 134217700 (*Rust re-measured after switching its closures from `Rc` to `Box`)
- **Implementation:** The tree is `make(n) = Node(t, n, t)` with `t = make(n-1)`, so subtrees are shared as in the original. Fun uses an external iterator, `data Step { Done, Yield(v, next: Gen) }` with `codata Gen { resume(): Step }`, built by a CPS in-order traversal, and a tail-recursive sum. OCaml, SML and Rust use the same thunk structure (Rust: `Rc` tree nodes and `Box<dyn FnOnce() -> Step>`, since each continuation is resumed at most once, with an iterative sum loop). Effekt and Koka use a `yield` effect whose handler wraps the one-shot resumption in a `Thunk(value, next)` step value, as in the original.
- **Design decisions:** Effekt passes the tree to `generate` instead of a block parameter, which does not change what is computed. The result is 2^(n+1) - n - 2, so no modulus is needed.
- **Review:** Both reviewers found no issues.
- **Open points:** Koka takes about 30 s on the full run, much slower than the others but under the 60 s limit.

### ParsingDollars
The effect-handlers-bench parsing_dollars benchmark: a feeder produces n lines (line i has i '$' characters and a newline) one character at a time, and a parser counts the dollars per line and sums the counts. It stresses tail-resumptive effects (read, emit) plus an abortive stop.
- **Args:** `args = ["1", "6000"]`, `test_args = ["1", "10"]` (expected `55`), suite `custom`
- **Full run (s, final check):** scc 0.44, Rust 0.34*, OCaml 0.22, Effekt 0.43, MLton 0.11, SML/NJ 0.11, Koka 0.97 - all print 18003000 (*Rust re-measured after switching its closures from `Rc` to `Box`)
- **Implementation:** Fun uses `codata Feeder { read(s): Read }` returning `data Read { R(c, next: Feeder) }`; at the end of input the feeder escapes with `goto k (s)` to a label in `run`. OCaml (exception), SML (`SMLofNJ.Cont` callcc/throw, .mlb includes sml-nj.mlb) and Rust (`Box<dyn Fn(i64) -> Result<Read, i64>>` with `?`, and parse as a loop) mirror this structure. Effekt and Koka follow the original: read, emit and stop effects with handlers `sum { catch { feed(n) { parse(0) } } }`, read and emit tail-resumptive, stop abortive, handler state in mutable variables.
- **Design decisions:** In the Fun-style ports the parser threads the running sum through every `read`, so the escape can carry it; this replaces the separate summing handler. The input starts at line 1, as the spec says; the original starts at i = 0 (an extra empty line), which only changes the work by O(n) and not the result n(n+1)/2. On an invalid character the Fun-style ports return the sum while Effekt and Koka perform stop; this branch is never reached.
- **Review:** Both reviewers found no issues.
- **Open points:** The scc full run measured 0.44 s, just under the 0.5 s target; a slightly larger n (e.g. 6500) would bring it into range. MLton is extremely fast (about 0.03-0.1 s), most likely because whole-program optimisation turns the feeder into a tight loop; its output matches.

### HandlerSieve
The effect-handlers-bench handler_sieve benchmark: sum the primes up to n, where each prime found installs a new filter that rejects its multiples and wraps the previous filter. It stresses deeply nested handlers (Effekt, Koka) or long closure chains.
- **Args:** `args = ["1", "50000"]`, `test_args = ["1", "100"]` (expected `1060`), suite `custom`
- **Full run (s, final check):** scc 1.29, Rust 0.51*, OCaml 1.30, Effekt 0.64, MLton 1.19, SML/NJ 1.50, Koka 6.67 - all print 121013308 (*Rust re-measured after switching its closures from `Rc` to `Box`)
- **Implementation:** Fun uses `codata Filter { is_prime(e): Bool }`, each prime wrapping a new filter around the previous one; Rust a `Box<dyn Fn(i64) -> bool>` chain built in a while loop; OCaml and SML a closure chain. Effekt and Koka use an effect `prime(e): Bool` with one nested handler per prime that rejects multiples and otherwise forwards to the enclosing handler (`resume(do prime(e))` in Effekt, `with fun prime(e)` in Koka); the outermost handler returns true.
- **Design decisions:** The loop stops at i > n, summing primes up to and including n as the spec asks; the original stops at i >= n. Neither the test nor the full n is prime, so the results are the same either way.
- **Review:** Both reviewers found no issues.
- **Open points:** Koka is the slowest (about 7-17 s depending on load), the cost of its nested handlers.

### Triples
The effect-handlers-bench triples benchmark: count the triples n >= i > j > k >= 1 with i + j + k = s by backtracking search, summing a hash of each triple modulo 1000000007. It stresses multi-shot resumptions (Effekt, Koka) or two-continuation backtracking.
- **Args:** `args = ["57", "200", "200"]`, `test_args = ["1", "10", "10"]` (expected `779312`), suite `custom`
- **Full run (s, final check):** scc 0.54, Rust 3.95, OCaml 0.43, Effekt 4.61, MLton 0.43, SML/NJ 0.22, Koka 48.42 - all print 306102599
- **Implementation:** Fun, OCaml, SML and Rust use a success/failure continuation encoding: `Fk { fail() }` and `Sk { succeed(v, fk) }` (codata in Fun, closures elsewhere, `Rc<dyn Fn>` in Rust); `choice(n)` tries n first and its failure continuation retries n - 1. Effekt and Koka use flip and fail effects as in the original: the flip handler returns `(resume(true) + resume(false)) % P` and fail returns 0, with flip outside and fail inside.
- **Design decisions:** Koka uses int64 instead of the original's int, the suite convention. The args use a smaller n with more iterations: in Rust the continuation calls are not tail calls (an owned Rc is dropped after each call), so the stack grows with the total number of search steps (about n^3/6 per iteration). Lowering n and raising iters by the same factor keeps total work about the same while cutting Rust's peak memory from about 550 MB to about 165 MB.
- **Review:**
  - [minor] Rust's stack grows with the search size, which makes it about 10x slower than OCaml, and the build notes blamed Rc closure allocation -> left as is: inherent to Rc-based continuation passing in stable Rust (no guaranteed tail calls); the correct explanation is deep non-tail stack growth.
  - [minor] Rust's peak memory (about 550 MB) got a full run killed once on the shared machine -> fixed: n lowered and iters raised by the same factor, peak now about 165 MB.
- **Open points:** Koka takes about 43 s on the full run because multi-shot resume is expensive there, which leaves little headroom under 60 s. Rust is much slower than the other compiled languages and uses far more stack, for the reason above.

### Streams
A folklore streams benchmark: infinite, non-memoized streams of naturals are mapped, filtered and zipped, and the first n elements are summed modulo 1000000007. It stresses closure allocation and repeated recomputation through codata or thunks.
- **Args:** `args = ["1", "10000000"]`, `test_args = ["1", "10"]` (expected `360`), suite `custom`
- **Full run (s, final check):** scc 0.86, Rust 1.29*, OCaml 0.54, Effekt 2.58, MLton 0.54, SML/NJ 0.32, Koka 0.97 - all print 614474972 (*Rust re-measured after switching its closures from `Rc` to `Box`)
- **Implementation:** nats from 0, s1 = map(x => (x*x) % 1000, nats), s2 = filter(x => x % 3 != 0, nats), s3 = zip_with(+, s1, s2), then a tail-recursive take-sum. Fun uses `codata Stream { uncons(): Cell }` with `data Cell { SCons(hd, tl: Stream) }`; OCaml and SML `unit -> cell`, Rust `Box<dyn Fn() -> Cell>` (the map, filter and zip functions are `Rc`, because every cell shares them; sum as a while loop), Effekt `() => Cell at {}`, Koka `() -> div cell`. This is essentially OCaml's Seq type. Nothing is memoized anywhere.
- **Design decisions:** The spec's `codata Stream { head(): i64, tail(): Stream }` was replaced by a single `uncons` destructor returning data, in every language. Codata is call-by-name in Fun, so passing `s.tail()` as an argument builds unshared chains of pending destructor calls that every observation re-walks; the head/tail draft had polynomial (roughly cubic) cost and timed out even at small n. Matching on the result of `uncons` binds the tail as a value, which makes the Fun version linear; Generator uses the same encoding (`resume(): Step`). The reason is documented in the .sc header.
- **Review:** Both reviewers found no issues.
- **Open points:** Decide whether the uncons encoding is acceptable; the alternative is to drop the Fun variant. A natural head/tail stream program in Fun has superlinear cost because codata is call-by-name without sharing. This is by design but may be worth noting for users of the language.

### StateMonad
A state monad over a single integer, used to run a monadic loop that folds `s = (s*31 + i) % 1000000007` for i = 1..n and prints the final state (folklore). It stresses closure allocation and calls through higher-order functions.
- **Args:** `args = ["10", "2500000"]`, `test_args = ["1", "10"]` (expected `640798388`), suite `custom`
- **Full run (s, final check):** scc 0.76, Rust 3.99*, OCaml 0.54, Effekt 0.54, MLton 0.43, SML/NJ 0.33, Koka 0.54 - all print 835187951 (*Rust re-measured after switching its closures from `Rc` to `Box`)
- **Implementation:** `codata State { run(s): Pair }` with `data Pair { P(value, state) }` and ret/bind/get/put. Each loop step is built from nested binds (`bind(get, s => bind(put(...), _ => loop(i+1, n)))`), not written as a direct loop, so the next step is only built when the continuation runs. Rust uses `Box<dyn Fn>`, Effekt boxed functions, Koka function aliases, and OCaml/SML curried closures.
- **Design decisions:** The full run is split into 10 iterations of a smaller n, not one large n. Rust has no guaranteed tail calls and `f(v)(s2)` keeps the temporary Rc alive, so Rust holds the whole closure chain plus about 2 stack frames per step (O(n) memory). With n = 25M the Rust run went over 2.5 GB RSS and was killed. scc, OCaml, SML, Effekt and Koka run the loop in constant stack. No heap_size needed.
- **Review:** Both reviewers found no issues.
- **Open points:** Rust is several times slower than the other languages (about 4 s against under 1 s) because running the O(n) chain of boxed closures recurses deeply (Rust has no tail calls). Like Church, `main_loop` repeats the same computation without feeding in the iteration index.

### ParserCombinators
Parses and evaluates random arithmetic expressions with a small parser-combinator library (folklore). It stresses closure-based parsers built from combinators and backtracking over immutable token lists.
- **Args:** `args = ["1", "2500", "1000"]`, `test_args = ["1", "3", "10"]` (expected `32890706`), suite `custom`
- **Full run (s, final check):** scc 0.88, Rust 1.64*, OCaml 0.78, Effekt 1.72, MLton 0.54, SML/NJ 0.32, Koka 0.76 - all print 545875669 (*Rust re-measured after switching its closures from `Rc` to `Box`)
- **Implementation:** An LCG-driven random tree with n leaves is serialized right to left onto a token list (Num/Plus/Times/LParen/RParen). Operands of `*` are parenthesized unless they are numbers. `+` subtrees are not, which gives the same value because addition is associative. The parser is `codata Parser { parse(ts): Result }` with Result Fail | Ok(v, rest), built from number, symbol, seq, alt, map and many (a fold). The grammar is expr = term ('+' term)*, term = factor ('*' factor)*, factor = num | '(' expr ')', evaluated mod 1000000007 while parsing. Rust uses `Box<dyn Fn>` parsers (no parser is shared) and an Rc token list, Effekt boxed functions, Koka function aliases.
- **Design decisions:** Fun has no global constants, so the recursive reference to expr goes through `delayed_expr`, and the parser graph is rebuilt on each expr() call (the same in every language). Each parse uses the next LCG seed, so no work can be hoisted. The result type is `ParseResult` in Rust, Effekt and Koka (`Result` clashes with a built-in), and map is `pmap` in Effekt and Koka. Koka's `POk` has its fields in the order (rest, v): with the natural order (v, rest), Koka 3.2.9 at -O2 produces a binary that segfaults even on the test args. A comment in the .kk file explains this.
- **Review:** Both reviewers found no issues.
- **Open points:** The `POk` field order in Koka works around a Koka compiler bug. It may be worth reporting upstream and reverting once fixed.

### TreeFind
Searches a complete binary tree of LCG values depth-first for a target, escaping on the first hit with value+depth (0 if there is none), and sums the results over m queries (folklore). It stresses non-local exit from deep recursion.
- **Args:** `args = ["1", "13", "8000"]`, `test_args = ["1", "10", "50"]` (expected `1265`), suite `custom`
- **Full run (s, final check):** scc 0.86, OCaml 0.22, Effekt 0.97, MLton 0.32, SML/NJ 0.32, Koka 0.65 - all print 2540084
- **Implementation:** The tree is `Leaf | Node(left, v, right)`. A node with seed s holds (s/65536) % 10000, and its children get seeds lcg(s) and lcg(s+1). Query q targets the q-th LCG value % 1000. The escape uses label/goto in Fun, an exception in OCaml, `SMLofNJ.Cont` callcc/throw in SML (the .mlb includes sml-nj.mlb), an effect with try/with in Effekt and a `ctl` in Koka.
- **Design decisions:** There is no Rust version on purpose. OCaml forces left-before-right evaluation with `let a = find l ... in a + find r ...`, because OCaml evaluates `+` operands right to left. This keeps the first hit identical in every language. At the full size a bit over half of the queries hit, so the run mixes early escapes with full traversals. The tree is rebuilt inside each run.
- **Review:** Both reviewers found no issues.
- **Open points:** The test args produce only 2 hits out of 50 queries, so the test exercises the escape path only lightly (still enough to catch a wrong escape).

### QueensCPS
Counts n-queens solutions with success and failure continuations (folklore). It stresses continuation-passing style: allocating and calling many short-lived continuations.
- **Args:** `args = ["1", "10", "50"]`, `test_args = ["1", "6", "3"]` (expected `12`), suite `custom`
- **Full run (s, final check):** scc 0.86, Rust 2.16, OCaml 0.33, Effekt 1.07, MLton 0.32, SML/NJ 0.44, Koka 1.07 - all print 36200
- **Implementation:** Fun uses `codata FailK { fail(c) }` and `SuccK { succeed(qs, c, fk) }`. The other languages use closures (Rust `Rc<dyn Fn>`, Effekt boxed functions, Koka function aliases). Queens are placed column by column and checked against an immutable list of earlier queens. `try_rows` builds a failure continuation that tries the next row, which is also how unsafe rows are skipped and how the search backtracks. The top-level success continuation adds one and backtracks through the failure continuation, and the top-level failure continuation returns the count.
- **Design decisions:** The count is threaded through the continuations as an accumulator, and the m repetitions pass it on to each other (`queens(n, acc)`), so later runs depend on earlier ones and the loop cannot be hoisted. Rust computes `safe` before allocating `fk2` while the other languages allocate first; both are always done, so the work is the same.
- **Review:** Both reviewers found no issues.

### Nbe
Normalization by evaluation for the untyped lambda calculus with de Bruijn indices: it normalizes `add (mul m n) m` on Church numerals and reads the result back to an integer, summing over varying m (folklore). It stresses closures as semantic functions and the allocation of terms and values.
- **Args:** `args = ["1", "200", "200"]`, `test_args = ["1", "10", "10"]` (expected `605`), suite `custom`
- **Full run (s, final check):** scc 0.75, Rust 0.53, OCaml 0.43, Effekt 0.76, MLton 0.22, SML/NJ 0.65, Koka 0.22 - all print 4040100
- **Implementation:** Terms are Var | Lam | App. Values are VLam(Fun) | VNeutral(Neutral), with neutral variables as de Bruijn levels and `codata Fun { apply(v): Value }` (Rust `Rc<dyn Fn(Value) -> Value>`, Effekt boxed functions, closures elsewhere). Environments are lists (an Rc list in Rust). Readback converts levels to indices, and the result is read back by counting the App nodes in the normal form.
- **Design decisions:** The loop varies m (m = i for i = 1..k) with n fixed, so the work cannot be hoisted. `fun` is a reserved word in Koka, so the App field is named `func` there, and Koka names its helpers `add_term`/`mul_term` to avoid clashes with std.
- **Review:**
  - [minor] (both reviewers) The scc full run took 0.33-0.44 s, below the 0.5-2 s target -> fixed by raising k from 150 to 200 in the args (scc now about 1 s).

### Interp
An environment-based interpreter for a small lambda calculus with integers, running naive fib(n) (folklore). It stresses tree-walking evaluation, closure values and environment lookups.
- **Args:** `args = ["1", "30"]`, `test_args = ["1", "10"]` (expected `55`), suite `custom`
- **Full run (s, final check):** scc 0.54, Rust 0.32, OCaml 0.22, Effekt 0.53, MLton 0.21, SML/NJ 0.32, Koka 0.43 - all print 832040
- **Implementation:** The expression language has Lit, Var (de Bruijn), Lam, App, Add, Sub, IfZero and Fix. Values are IntV | Clo(body, env) | FixClo(body, env), and environments are immutable lists (an Rc list in Rust, with Rc expressions). The interpreted program is `(\fib. fib n) (fix fib. \x. ifzero x 0 (ifzero (x-1) 1 (fib(x-1) + fib(x-2))))`, built at run time from n.
- **Design decisions:** Recursion uses a `Fix` node and an extra value constructor `FixClo`, beyond the spec's IntV | Clo, because a recursive closure cannot point to itself without mutation or a cyclic environment. Applying a FixClo evaluates the body in `v :: FixClo :: env`, so Var 0 is the argument and Var 1 the function itself, as a comment in every file explains. On bad input every language behaves the same: `nth` past the end returns IntV 0, and `as_int` of a closure is 0.
- **Review:** Both reviewers found no issues.
- **Open points:** The scc full run is near the bottom of the 0.5-2 s target (about 0.55-0.65 s). One reviewer suggested raising n by 1 (about 0.9 s), which is optional.

### BytecodeVM
A stack-machine interpreter running a loop-heavy bytecode program parameterized by n (folklore). It stresses instruction dispatch on a large sum type and functional list updates.
- **Args:** `args = ["1", "700000"]`, `test_args = ["1", "10"]` (expected `498996353`), suite `custom`
- **Full run (s, final check):** scc 1.60, Rust 1.18, OCaml 0.65, Effekt 1.29, MLton 0.64, SML/NJ 0.43, Koka 1.40 - all print 539992118
- **Implementation:** 13 instructions (Push, Add, Sub, Mul, Mod, Lt, Jmp, Jz, Load, Store, Dup, Pop, Halt). The program is an immutable list fetched by index with `nth_instr` on every step, the 3 locals are a list rebuilt by `set_slot`, and the stack is a list. The five binary instructions share one `binary` helper selected by an op code. The program loops over i < n computing `acc = (acc*31 + (i*i - i) % 7) % 1000000007` and runs `Load 0; Pop` before Halt so that every instruction is executed.
- **Design decisions:** Rust runs the dispatch as a `loop` with mutable pc/stack/locals instead of tail recursion (a comment explains this); the stack, locals and program are still Rc lists. Rust builds the program list from a literal array with a local loop. Effekt nullary constructors take `()`.
- **Review:**
  - [minor] (both reviewers) The program never executed Sub -> fixed: the loop term changed from (i*i) % 7 to (i*i - i) % 7 in all 6 program definitions, with jump targets renumbered. The value stays non-negative, so mod behaves the same in every language.
  - [minor] The scc full run took about 2.1-2.3 s, at or above the top of the target -> fixed by lowering n from 1000000 to 700000 (scc now about 1.6 s).

### Unify
First-order Robinson unification with an occurs check on LCG-generated term pairs (folklore). It stresses recursive traversal of terms and association-list lookups.
- **Args:** `args = ["1", "10000", "12"]`, `test_args = ["1", "100", "8"]` (expected `59354`), suite `custom`
- **Full run (s, final check):** scc 1.40, Rust 6.19, OCaml 0.43, Effekt 1.83, MLton 0.86, SML/NJ 0.54, Koka 1.07 - all print 6162255
- **Implementation:** Terms are V(i64) | F(sym, List[Term]). Substitutions are triangular association lists (newest binding first), with `walk`, an `occurs` check through walk, and `unify`/`unify_list` threading the substitution. Fun returns `data Result { Failed, Unified(s) }`, the other languages option/maybe (Rust uses `?`). Rust uses Rc lists and `Rc<Term>`.
- **Design decisions:** Generation uses only the upper LCG bits (s/65536), because the low bits of this LCG are poor. Random terms have depth at most d, with variables 0..5 and constants as leaves. A random sigma binds variables 0..5 to depth-2 terms over separate variables 6..11. Pair k depends on k % 4: (t, sigma t), (sigma t, t), the first with a cyclic binding that mostly fails the occurs check, and two independent terms that mostly clash. About 62% of pairs unify. The checksum is succ*1000 + (sum of sizes of the resolved unified terms) % 1000, a "documented similar" checksum allowed by the spec, defined in a comment at the top of Unify.sc. It does not depend on which way variable-to-variable bindings point. In Koka, `as` is a keyword (parameters renamed ts1/ts2) and the size function is `term_size`.
- **Review:** Both reviewers found no issues.
- **Open points:** The checksum sums the sizes of the resolved unified terms rather than the size of the mgu itself (a deviation from the spec's wording that it explicitly allows). Rust is the slowest language (about 2.5-2.9 s) because of Rc allocation and reference counting.

### Dpll
A DPLL SAT solver run on m random 3-SAT instances near the phase transition (folklore). It stresses list-of-list rebuilding and deep backtracking.
- **Args:** `args = ["1", "60", "50"]`, `test_args = ["1", "10", "20"]` (expected `8101`), suite `custom`
- **Full run (s, final check):** scc 0.75, Rust 1.62, OCaml 0.75, Effekt 1.30, MLton 0.54, SML/NJ 0.65, Koka 0.32 - all print 38138
- **Implementation:** CNF is `List[List[i64]]` of nonzero literals. The solver checks for no clauses left (sat), then for an empty clause (unsat), then propagates the first unit clause (not a decision), and otherwise splits on the first literal of the first clause, trying l and then -l. `assign` drops clauses containing the literal and removes its negation from the rest. Rust uses an Rc list and borrows.
- **Design decisions:** Each formula has round(4.26*v) clauses, computed in integers as (426*v + 50)/100. One LCG step picks the variable and the next one the sign, and a variable already in the clause is redrawn. The seed and the decision count carry over from one instance to the next, so the result depends on all the work. The output is sat*1000 + decisions % 1000. Koka renames `contains`/`remove` to `contains_lit`/`remove_lit` to avoid std clashes. The full-run m was raised from 40 to 60 because scc was near the bottom of the target.
- **Review:** Both reviewers found no issues.

### Sudoku
Bird's functional Sudoku solver (Functional Pearl), solving three hard-coded puzzles n times and printing a checksum over all cells of all solutions. It stresses list-heavy functional code: transposition, pruning and search over matrices of lists.
- **Args:** `args = ["1", "15"]`, `test_args = ["1", "2"]` (expected `437290162`), suite `custom`
- **Full run (s, final check):** scc 0.96, Rust 2.15, OCaml 0.53, Effekt 1.73, MLton 0.53, SML/NJ 0.54, Koka 0.54 - all print 780831720
- **Implementation:** Follows the pearl closely: matrices are lists of rows, `choices`, `cols` as zipWith (:), `boxs` as unpack . map cols . pack, prune = pruneBy boxs . pruneBy cols . pruneBy rows with `reduce`/`minus`, `blocked` = void || not safe, `expand` on the first cell with the fewest choices, and `search` with prune after every expansion. Immutable linked lists everywhere (Rust uses Rc lists, with only shallow clones).
- **Design decisions:** The puzzles are the Wikipedia example, Project Euler 96 grid 01 and the first puzzle of the "top95" set. Repetition r relabels the digits with d -> ((d + r) % 9) + 1, which permutes 1..9, so each repetition solves a different but equally hard puzzle and the loop cannot be hoisted. The checksum is ((acc*31) + d) % 1000000007 over every cell of every solution.
- **Review:** Both reviewers found no issues.
- **Open points:** The relabelling repeats every 9 values of r, so at the full size repetitions 10 onward re-solve the puzzles of the first ones. All the work is still done, since nothing is memoized.

### Knapsack
Naive exponential 0/1 knapsack recursion over n LCG-generated items (folklore). It stresses non-tail recursion with branching and reading an immutable list. It allocates almost nothing.
- **Args:** `args = ["1", "27"]`, `test_args = ["1", "10"]` (expected `3452`), suite `Folklore to Fact`
- **Full run (s, final check):** scc 1.30, Rust 0.43, OCaml 0.85, Effekt 1.50, MLton 0.65, SML/NJ 0.76, Koka 0.64 - all print 9337
- **Implementation:** an immutable linked list of `Item(weight, value)` built from the LCG with seed 42, using two LCG steps per item (weight `x1 % 100 + 1`, value `x2 % 1000 + 1`). The capacity is half the total weight. `best` always computes the skip branch, and adds the take branch through `max` only when `w <= cap`. There is no memoisation.
- **Design decisions:** Rust uses an `Rc` list traversed by reference, with `Item` stored inline as a struct. Koka gives `best` and `total_weight` the `total` effect. The full n was raised from 25 to 27 because scc took only about 0.3 s at 25. `main_loop` does not feed the iteration index into the computation, which is harmless with iters = 1.
- **Review:** Both reviewers found no issues.

### Hanoi
Towers of Hanoi for n disks, building the full list of moves (folklore). It stresses allocation of a large list (2^n - 1 cells) through non-tail recursion with an accumulator.
- **Args:** `args = ["10", "20"]`, `test_args = ["1", "10"]` (expected `439376045`), `heap_size = 128` MiB, suite `Folklore to Fact`
- **Full run (s, final check):** scc 1.40, Rust 0.75, OCaml 1.19, Effekt 1.18, MLton 0.86, SML/NJ 2.35, Koka 0.54 - all print 133928543
- **Implementation:** `hanoi(n-1, from, via, to, Cons(Move(from,to), hanoi(n-1, via, to, from, acc)))` builds the moves in standard order. The result is the list length plus a checksum `(acc*31 + from*3 + to) mod 1000000007`. OCaml and SML use built-in lists, Effekt and Koka their prelude lists, and Rust an `Rc` list with a `Copy` Move struct that is only borrowed for traversal.
- **Design decisions:** `heap_size = 128` because one run holds about 1M Cons+Move cells. The full run uses 10 iterations, and the iteration counter is not fed into `run`. This matches the reference benchmarks, and Rust's time shows the work is not hoisted.
- **Review:** Both reviewers found no issues.

### Josephus
The Josephus problem simulated with a functional two-list queue (folklore). It stresses many small allocations and pattern matching on lists.
- **Args:** `args = ["1", "10000", "75"]`, `test_args = ["1", "20", "10"]` (expected `86`), suite `Folklore to Fact`
- **Full run (s, final check):** scc 0.98, Rust 1.19, OCaml 0.65, Effekt 2.90, MLton 0.65, SML/NJ 0.54, Koka 0.76 - all print 338879
- **Implementation:** the queue is a front list plus a reversed rear list (`rev_loop` refills the front when it runs out). `rotate` moves k-1 people to the back and `pop` removes the k-th, until one person remains. The printed value is the sum of the survivors for k = 2..kmax, and each k rebuilds the queue with `range(1, n)`. Fun has `Queue` and `Pop` data types. Rust uses an `Rc` list with `Rc::unwrap_or_clone`, which never actually copies because every list has a single owner. It returns a `(i64, Queue)` tuple from a pop.
- **Design decisions:** the spec leaves the repetition over k open. The sum over k = 2..kmax is documented in the source. Values stay below about 7.5e5, so no modular reduction is needed.
- **Review:** Both reviewers found no issues.

### Fannkuch
fannkuch-redux from the Benchmarks Game, done on immutable lists. It stresses list manipulation (prefix rotation, prefix reversal) and the permutation-generation control flow.
- **Args:** `args = ["5", "9"]`, `test_args = ["1", "7"]` (expected `22816`), suite `custom`
- **Full run (s, final check):** scc 0.96, Rust 2.36, OCaml 0.43, Effekt 2.58, MLton 0.53, SML/NJ 0.43, Koka 0.76 - all print 862930
- **Implementation:** permutations are generated in the reference program's order. The count list for indices r..n-1 starts as `range(2, n)`, `next_perm` rotates the first r+1 elements left with `insert_at`, and `reset_counts` rebuilds the lower counters. A flip reverses the first h elements while the head is not 1. The checksum alternates sign by permutation index, starting at +1. The program prints `checksum*100 + maxflips`. Rust uses `Rc` lists with `Rc::unwrap_or_clone`. Its clones copy only the top node, and the list is moved rather than copied once it is unique.
- **Design decisions:** the result is non-negative for every n >= 3, so no sign handling was added. Only n = 2 would print a negative value (-99). Rust is slower than the other languages because it does one malloc per cons, as in the other `Rc`-list benchmarks.
- **Review:** Both reviewers found no issues.

### McCarthy91
McCarthy's 91 function with nested recursion (folklore, Gabriel-style). It stresses deep non-tail nested calls with no allocation.
- **Args:** `args = ["1", "10000000"]`, `test_args = ["1", "300"]` (expected `32151`), suite `Folklore to Fact`
- **Full run (s, final check):** scc 1.39, Rust 0.87, OCaml 1.18, Effekt 1.18, MLton 1.29, SML/NJ 1.07, Koka 0.32 - all print 1152550000
- **Implementation:** `mc91(n) = n > 100 ? n - 10 : mc91(mc91(n + 11))`, summed by a tail-recursive accumulator loop. It is a line-for-line port in every language.
- **Design decisions:** the program sums `mc91(i % 200)` for i in [0, n), not `mc91(i)` for i in 0..n as the spec says. With the literal spec at n = 10^7, almost every call takes the trivial `n - 10` branch. With `% 200`, about half the calls recurse, which is about 52.5 calls per element on average. The header comment of every variant explains this.
- **Review:**
  - [minor] The code computes something different from the spec wording (`i % 200`, exclusive upper bound) -> left as is: the deviation is deliberate, documented and consistent in all variants. Both the reviewer and the fix step think it makes the better benchmark.
- **Open points:** the spec text still says "sum over i in 0..n of mc91(i)". Please accept the deviation, or reword the description to "sum over i in [0, n) of mc91(i % 200)".

### Hofstadter
Hofstadter's Female/Male sequences by naive mutual recursion (folklore). It stresses mutually recursive, non-tail calls (about 2.5e8 calls at full size) with no allocation.
- **Args:** `args = ["1", "110"]`, `test_args = ["1", "20"]` (expected `265`), suite `Folklore to Fact`
- **Full run (s, final check):** scc 0.96, Rust 0.43, OCaml 0.43, Effekt 1.08, MLton 0.76, SML/NJ 0.65, Koka 0.21 - all print 7572
- **Implementation:** `F(0)=1, M(0)=0, F(n)=n-M(F(n-1)), M(n)=n-F(M(n-1))`, with no memoisation, and a tail-recursive `sum_loop` adds `F(i)+M(i)` for i in 0..n. The structure is the same in every language.
- **Design decisions:** the full n was raised from 100 to 110 because scc took 0.55 s at 100, at the low edge of the target.
- **Review:** Both reviewers found no issues.
- **Open points:** Koka is much faster than every other language, Rust included, and takes about the same time at n = 100 and n = 110, although the work roughly doubles. Its output is correct, and with iters = 1 there is no repeat loop to hoist. The likely cause is the C backend optimising the mutual recursion. Keep this in mind when comparing Koka on this benchmark.

### MillerRabin
Deterministic Miller-Rabin primality test (bases 2, 3, 5, 7), counting the primes in a window just below 10^9 (folklore number theory). It stresses integer arithmetic and small recursive helpers, with no allocation.
- **Args:** `args = ["1", "1000000"]`, `test_args = ["1", "1000"]` (expected `45`), suite `custom`
- **Full run (s, final check):** scc 0.76, Rust 0.32, OCaml 0.53, Effekt 0.43, MLton 0.87, SML/NJ 0.65, Koka 0.87 - all print 47957
- **Implementation:** n-1 is split as d*2^s (`odd_part`, `two_exponent`), `powmod` does recursive repeated squaring, and `squarings` repeats the squaring step up to s-1 times. A base is skipped when `a % n == 0`, and small and even n are handled first. `count_loop` counts primes in [10^9 - n, 10^9) and feeds i into `is_prime`.
- **Design decisions:** Fun has no `&&`/`||`, so its predicates return 0/1 `i64` through nested ifs, and `count_loop` adds `is_prime(i)` directly. The other languages use bool with short-circuit operators, which is the same algorithm. Moduli are below 2^30, so products stay below 2^60. This is safe for 63-bit OCaml and SML/NJ ints, and MLton is built with `-default-type int64`.
- **Review:** Both reviewers found no issues.

### Levenshtein
Edit distance between pairs of LCG-generated sequences over the alphabet 0..3 (classic DP, folklore). It stresses building immutable list rows: each DP row is a fresh linked list built from the previous one.
- **Args:** `args = ["1", "1000", "50"]`, `test_args = ["1", "20", "2"]` (expected `25`), suite `custom`
- **Full run (s, final check):** scc 1.85, Rust 1.81, OCaml 0.97, Effekt 1.83, MLton 0.64, SML/NJ 0.96, Koka 0.43 - all print 26383
- **Implementation:** for each pair p in [0, k), two length-n sequences use seeds 42+p and 4242+p, with symbols `(x / 65536) % 4`. `row_loop` builds each new row as an immutable list, carrying diag/up/left, and computes `min(up+1, left+1, diag+cost)`. `distance` takes the last element of the final row, and the program prints the sum over the k pairs. Rust uses an `Rc` list passed by reference and takes `prev` by value, so each old row is dropped as soon as the next one is built.
- **Design decisions:** the spec's seeds 42 and 4242 are pair 0. Later pairs offset both seeds by p, which is documented in each file's header. Koka names the helper `last_elem` to avoid a clash with std.
- **Review:** Both reviewers found no issues.
- **Open points:** Koka is the fastest language here, most likely because Perceus reuses the previous row's cells in place. That is general Koka behaviour, nothing in the source asks for it, but it affects what this benchmark measures for Koka.

### FloydWarshall
All-pairs shortest paths (Floyd-Warshall) on a list-of-lists matrix (classic algorithm, folklore). It stresses rebuilding a large immutable matrix n times with map/zip and indexed list access.
- **Args:** `args = ["1", "300"]`, `test_args = ["1", "30"]` (expected `45429`), suite `custom`
- **Full run (s, final check):** scc 0.43, Rust 1.29, OCaml 1.07, Effekt 1.50, MLton 0.43, SML/NJ 0.85, Koka 0.32 - all print 831709
- **Implementation:** the graph comes from an LCG with seed 42. Every pair (i, j), diagonal included, takes the next state in row-major order. With `r = x / 65536`, there is an edge with weight `((r/10) % 100) + 1` when `r % 10 < 3` (about 30% density). Otherwise the entry is INF = 1000000000, and the diagonal is 0. Rows stay in step through `skip(n, x)`. Each k step maps over the rows, takes `d[i][k]` with `nth(row, k)`, and zips the row with row k (`nth_row(m, k)`) to compute `min(dij, dik+dkj)`. The program prints the sum of finite distances mod 1000000007. Rust uses `Rc` lists.
- **Design decisions:** Rust's `fw_loop` calls `drop(m)` explicitly before the recursive call, because rustc does not eliminate tail calls and would otherwise keep every intermediate matrix alive.
- **Review:**
  - [major] Rust kept all n intermediate matrices alive, which is O(n^3) memory (about 1.3 GB RSS at full size, against 22 MB for OCaml), making it an unfair outlier -> fixed by dropping the old matrix before recursing. The output is unchanged.
- **Open points:** scc's full run was about 0.44-0.55 s in the reviews, at or just below the 0.5-2 s target. One reviewer suggested n of about 330 for more margin (optional).

### Dijkstra
Single-source shortest paths from node 0 on a deterministic LCG directed graph (classic algorithm, folklore), using purely functional data structures. It stresses persistent balanced BSTs, a leftist heap and heavy allocation.
- **Args:** `args = ["1", "100000", "4"]`, `test_args = ["1", "50", "3"]` (expected `5860`), `heap_size = 256` MiB, suite `custom`
- **Full run (s, final check):** scc 1.38, Rust 0.75, OCaml 0.64, Effekt 0.86, MLton 0.75, SML/NJ 0.75, Koka 0.33 - all print 29842664
- **Implementation:** nodes 0..n-1 are generated in order, using two LCG states per edge (seed 42): target `(x1/16) % n`, weight `((x2/65536) % 100) + 1`. The adjacency map and the distance table are persistent balanced BSTs over [0, n). The priority queue is a leftist heap of (dist, node) with lazy deletion, and `dijkstra` and `relax` are mutually recursive. The program prints the sum of reachable distances mod 1000000007.
- **Design decisions:** `heap_size = 256`, because the scc full run segfaulted on the default 32 MiB heap (the adjacency alone holds 400k edges). Rust uses `Box` for the uniquely owned adjacency tree, edge lists and heap, and `Rc` for the persistent distance tree. Koka renames `merge`/`insert`/`rank` to `heap_merge`/`heap_insert`/`heap_rank` to avoid clashes with std.
- **Review:**
  - [minor] Rust kept every old distance-tree version, plus about 2 Box shells per pop, alive until the whole recursion returned (roughly 150 MB of dead nodes) -> fixed: `relax` calls `drop(dist)` before recursing, and `dijkstra` moves the heap children out in a block so the shells are freed first. `merge` has the same pattern but was left as is, because its recursion is only O(log n) deep. Rust's time did not change.
