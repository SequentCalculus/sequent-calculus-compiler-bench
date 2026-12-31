use clap::Parser;
use lib::{benchmark::Benchmark, errors::Error, langs::BenchmarkLanguage};
use std::str;

#[derive(clap::Parser)]
pub struct Args {
    #[arg(short, long, value_name = "NAME")]
    name: Option<String>,
    /// Optional: heap size in MB, default is 512
    #[arg(long)]
    heap_size: Option<usize>,
    /// Optional: skip benchmarks with existing results
    #[arg(long, short)]
    skip_existing: bool,
    /// Optional: Run benchmark instead of hyperfine
    #[arg(long, short)]
    exec: bool,
    /// Optional: Exclude languages, comma-separated
    #[arg(long, value_delimiter = ',', group = "languages")]
    exclude_language: Vec<BenchmarkLanguage>,
    /// Optional: Only compare two scc versions
    #[arg(long, group = "languages")]
    scc_compare: bool,
    /// Optional: Exclude benchmark
    #[arg(long)]
    exclude_bench: Vec<String>,
}

fn run() -> Result<(), Error> {
    let args = Args::parse();
    let mut benchmarks;
    if let Some(name) = args.name {
        benchmarks = vec![Benchmark::new(&name, &args.exclude_language)?];
    } else {
        benchmarks = Benchmark::load_all(&args.exclude_language, &args.exclude_bench)?;
    }

    if args.scc_compare {
        for benchmark in benchmarks.iter_mut() {
            benchmark.languages = vec![BenchmarkLanguage::SccCompare, BenchmarkLanguage::Scc];
        }
    }

    for benchmark in benchmarks {
        if args.skip_existing && benchmark.results_exist()? {
            continue;
        }
        benchmark.compile_all()?;
        if args.exec {
            let out = benchmark.run_all(false)?;
            for output in out {
                println!(
                    "{}",
                    str::from_utf8(&output.stdout).expect("Could not read stdout")
                );
            }
        } else {
            benchmark.run_hyperfine_all()?;
        }
    }
    Ok(())
}

fn main() {
    match run() {
        Ok(_) => (),
        Err(err) => println!("Runner exited with error:\n{err}"),
    }
}
