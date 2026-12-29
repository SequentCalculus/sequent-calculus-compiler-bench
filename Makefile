stack_size = 3584000

.PHONY: test
test:
ifeq ($(name),)
	ulimit -s $(stack_size) && cargo test --all --no-fail-fast
else
	ulimit -s $(stack_size) && cargo test -p testsuite --test test-single -- $(name)
endif

.PHONY: check
check:
	cargo fmt --all -- --check
	cargo clippy

.PHONY: bench
bench:
ifeq ($(name),)
	ulimit -s $(stack_size) && cargo run
else
	ulimit -s $(stack_size) && cargo run -- -n $(name)
endif

non_scc_languages = --exclude-language rust,mlton,smlnj,ocaml,effekt,koka

.PHONY: bench-scc
bench-scc:
ifeq ($(name),)
	ulimit -s $(stack_size) && cargo run -- $(non_scc_languages)
else
	ulimit -s $(stack_size) && cargo run -- -n $(name) $(non_scc_languages)
endif

# Names of the two runs to compare
old = old
new = new

.PHONY: compare-scc
compare-scc:
	Rscript extract_scc.R "$(old)" "$(new)"
	cargo run -p report --bin compare_scc -- --old-label "$(old)" --new-label "$(new)" $(args)

.PHONY: plots
plots:
	cargo run -p report

.PHONY: clean
clean:
	find -name "*.cmi" -delete
	find -name "*.cmo" -delete
	find -name "*.cmx" -delete
	find -name "*.o" -delete
	find -name ".cm" -type d | xargs -r rm -r
	find -name ".koka" -type d | xargs -r rm -r
	rm -rf target_scc
