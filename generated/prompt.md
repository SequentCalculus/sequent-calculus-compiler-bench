Please produce roughly x benchmarks. Only produce benchmarks that are _. Interpret this last sentence as you like, and do not ask what it means.

# Languages

- Sequent Calculus Compiler (`.sc`)
- Rust
- MLton
- SML/NJ
- OCaml
- Effekt
- Koka

## Language Features

- integers
- functions
- tail calls
- loops
- algebraic data types
- first-class functions/closures

## Rules

Do not look at the existing benchmarks in `benchmarks/suite` and `benchmarks/generated`! You may look at everything else to figure out the grammar of scc and how to run the benchmarks to test results and timings and the format of test argument files.

Benchmarks

- compute a single number as the result
- are not constant-foldable
- scale with an input number n (linearly, quadratically, exponentially, anything goes)
- have a quick test for a small n (between 0.005s and 0.02s or something)
- have a slow benchmark for a large n (between 0.5s and 2s or something)
- do not use standard libraries or other libraries and reimplement everything themselves (even e.g. Lists)
- that already exist in the internet can be rewritten/changed, only use them as pure inspiration, you do not need to be faithful to the original

## Ideas

- classical benchmarks
- classical data structures
- classical algorithms

Roughly between 10 and 1000 lines of code each