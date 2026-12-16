#!/usr/bin/env python3
"""Generate the Takr benchmark (r7rs `takr`) in all 7 languages.

tak is split into 100 functions tak0 .. tak99. Function takK computes
  if !(y < x) then z else tak_a(tak_b(x - 1, y, z), tak_c(y - 1, z, x), tak_d(z - 1, x, y))
with the fixed indices of the original r7rs/Gabriel takr.scm (j = K + 1):
  a = j % 100, b = (37 * j) % 100, c = (11 * j) % 100, d = (17 * j) % 100,
e.g. tak0 -> tak1(tak37, tak11, tak17), tak1 -> tak2(tak74, tak22, tak34), tak99 -> tak0(tak0, tak0, tak0).
The entry point is tak0, so the result equals tak(x, y, z).

Usage: takr_gen.py [OUTDIR]   (default: the directory of this script)
"""
import subprocess
import sys
from pathlib import Path

N = 100
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent


def idx(k):
    j = k + 1
    return (j % N, (37 * j) % N, (11 * j) % N, (17 * j) % N)


def gen_sc():
    fs = []
    for k in range(N):
        a, b, c, d = idx(k)
        fs.append(f"""def tak{k}(x: i64, y: i64, z: i64): i64 {{
  if y < x {{
    tak{a}(tak{b}(x - 1, y, z), tak{c}(y - 1, z, x), tak{d}(z - 1, x, y))
  }} else {{
    z
  }}
}}
""")
    return "\n".join(fs) + """
def main_loop(iters: i64, x: i64, y: i64, z: i64): i64 {
  let res: i64 = tak0(x, y, z);
  if iters == 1 {
    println_i64(res);
    0
  } else {
    main_loop(iters - 1, x, y, z)
  }
}

def main(iters: i64, x: i64, y: i64, z: i64): i64 {
  main_loop(iters, x, y, z)
}
"""


def gen_rs():
    fs = []
    for k in range(N):
        a, b, c, d = idx(k)
        fs.append(f"""#[inline(never)]
fn tak{k}(x: i64, y: i64, z: i64) -> i64 {{
    if y < x {{
        tak{a}(tak{b}(x - 1, y, z), tak{c}(y - 1, z, x), tak{d}(z - 1, x, y))
    }} else {{
        z
    }}
}}
""")
    header = ("// The tak functions are marked #[inline(never)] because rustc's MIR inliner otherwise\n"
              "// fails on the 100-function mutual recursion with a query cycle error (E0391).\n\n")
    return header + "\n".join(fs) + """
fn main_loop(iters: u64, x: i64, y: i64, z: i64) {
    let res = tak0(x, y, z);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, x, y, z)
    }
}

fn main() {
    let mut args = std::env::args();
    args.next();
    let iters = args
        .next()
        .expect("Missing Argument iterations")
        .parse::<u64>()
        .expect("Iterations must be a number");
    let x = args
        .next()
        .expect("Missing Argument x")
        .parse::<i64>()
        .expect("x must be a number");
    let y = args
        .next()
        .expect("Missing Argument y")
        .parse::<i64>()
        .expect("y must be a number");
    let z = args
        .next()
        .expect("Missing Argument z")
        .parse::<i64>()
        .expect("z must be a number");
    main_loop(iters, x, y, z)
}
"""


def gen_ml():
    fs = []
    for k in range(N):
        a, b, c, d = idx(k)
        kw = "let rec" if k == 0 else "and"
        fs.append(f"""{kw} tak{k} x y z =
  if y < x then
    tak{a}
      (tak{b} (x - 1) y z)
      (tak{c} (y - 1) z x)
      (tak{d} (z - 1) x y)
  else z
""")
    return "\n".join(fs) + """
let rec main_loop iters x y z =
  let res = tak0 x y z in
  if iters = 1 then
    print_endline (string_of_int res)
  else main_loop (iters - 1) x y z

let main =
  let iters = int_of_string Sys.argv.(1) in
  let x = int_of_string Sys.argv.(2) in
  let y = int_of_string Sys.argv.(3) in
  let z = int_of_string Sys.argv.(4) in
  main_loop iters x y z
"""


def gen_sml():
    fs = []
    for k in range(N):
        a, b, c, d = idx(k)
        kw = "fun" if k == 0 else "and"
        fs.append(f"""  {kw} tak{k} x y z =
    if y < x then
      tak{a}
      (tak{b} (x - 1) y z)
      (tak{c} (y - 1) z x)
      (tak{d} (z - 1) x y)
    else z
""")
    return "structure Takr = struct\n" + "\n".join(fs) + """
  fun main_loop iters x y z =
  let val res = tak0 x y z
  in
    if iters = 1 then
      print ((Int.toString res) ^ "\\n")
    else main_loop (iters - 1) x y z
  end

  fun run args =
    let val iters = valOf (Int.fromString (hd args))
    val x = valOf (Int.fromString (hd (tl args)))
    val y = valOf (Int.fromString (hd (tl (tl args))))
    val z = valOf (Int.fromString (hd (tl (tl (tl args)))))
  in
    main_loop iters x y z
  end
end
"""


def gen_effekt():
    fs = []
    for k in range(N):
        a, b, c, d = idx(k)
        fs.append(f"""def tak{k}(x: Int, y: Int, z: Int): Int =
  if (y < x) {{
    tak{a}(tak{b}(x - 1, y, z), tak{c}(y - 1, z, x), tak{d}(z - 1, x, y))
  }} else {{
    z
  }}
""")
    return "import args\n\n" + "\n".join(fs) + """
def main_loop(iters: Int, x: Int, y: Int, z: Int): Unit = {
  val res = tak0(x, y, z)
  if (iters == 1) {
    println(res)
  } else {
    main_loop(iters - 1, x, y, z)
  }
}

def main() =
  commandLineArgs() match {
    case Cons(iters_str, Cons(x_str, Cons(y_str, Cons(z_str, Nil())))) =>
      with crash("Please provide Integer Arguments")
      val iters = string::toInt(iters_str)
      val x = string::toInt(x_str)
      val y = string::toInt(y_str)
      val z = string::toInt(z_str)
      main_loop(iters, x, y, z)
    case _ => panic("Expected Arguments \\"iters\\", \\"x\\", \\"y\\", \\"z\\"")
  }
"""


def gen_kk():
    fs = []
    for k in range(N):
        a, b, c, d = idx(k)
        fs.append(f"""fun tak{k}(x: int64, y: int64, z: int64): div int64 {{
  if y < x then
    tak{a}(tak{b}(x - 1.int64, y, z), tak{c}(y - 1.int64, z, x), tak{d}(z - 1.int64, x, y))
  else
    z
}}
""")
    return "module takr\n\nimport std/os/env\nimport std/num/int64\n\n" + "\n".join(fs) + """
fun main_loop(iters: int64, x: int64, y: int64, z: int64): <console, div> () {
  val res = tak0(x, y, z)
  if iters == 1.int64 then
    println(res)
  else
    main_loop(iters - 1.int64, x, y, z)
}

fun main(): <ndet, exn, console, div> () {
  val args = get-args()
  val iters = unjust(parse-int(unjust(head(args)))).int64
  val x = unjust(parse-int(unjust(head(tail(args))))).int64
  val y = unjust(parse-int(unjust(head(tail(tail(args)))))).int64
  val z = unjust(parse-int(unjust(head(tail(tail(tail(args))))))).int64
  main_loop(iters, x, y, z)
}
"""


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    files = {
        "Takr.sc": gen_sc(),
        "Takr.rs": gen_rs(),
        "Takr.ml": gen_ml(),
        "Takr_lib.sml": gen_sml(),
        "Takr.effekt": gen_effekt(),
        "takr.kk": gen_kk(),
        "Takr.mlb": "$(SML_LIB)/basis/basis.mlb\nlocal\n  Takr_lib.sml\nin\n  Takr_mlton.sml\nend\n",
        "Takr.cm": "Group is\n  $/basis.cm\n  Takr_lib.sml\n  Takr_nj.sml\n",
        "Takr_mlton.sml": "val _ = Takr.run (CommandLine.arguments())\n",
        "Takr_nj.sml": "structure Main = struct\n  fun main (_,args) =\n    let val _ = Takr.run (tl args) in\n"
                       "      OS.Process.success\n    end\nend\n",
    }
    for name, text in files.items():
        (OUT / name).write_text(text)
    subprocess.run(["rustfmt", "--edition", "2024", str(OUT / "Takr.rs")], check=True)


if __name__ == "__main__":
    main()
