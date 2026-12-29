# Contaminated val-split benchmarks (triaged for deletion)

**DO NOT USE THESE FILES.** All results in this directory are evaluations
on Pfam-seed v1.json **val** split families, drawn via the
`unified_benchmark_spec.json` (short) and `unified_benchmark_long_spec.json`
(long) specs that are also moved here. The SVI-BW training checkpoints
named `*_postfix_best_val.npz` were also selected on the same val set —
so model selection and final reporting were on the same data, which is
data-leakage contamination.

Discovered 2026-05-04 when the user noticed the SVI-VBEM launcher had
been pointed at `unified_benchmark_spec.json` for training (instant
data-leakage flag). Inspection revealed the spec had `split: val` baked
into its description, and that all 11 result JSONs in this directory
were therefore evaluations on the same set used for early-stopping.

## What's here

* `unified_benchmark_spec.json`, `unified_benchmark_long_spec.json` —
  the val-split specs that everything below was built on.
* `unified_benchmark_long_results.json`, `unified_reconstruction_benchmark.json` —
  earlier overall result blobs.
* Eleven `*_unified_short*.json` / `*_unified_long*.json` per-method
  result files (varanc_presence, varanc_presence_mixdom2 in 4 variants,
  fels21, fels40).

## Replacement

Use the test-split equivalents at
`experiments/unified_benchmark_test_spec.json` (200 fams, n_cols ∈
[12, 100]) and `experiments/unified_benchmark_long_test_spec.json` (200
fams, n_cols ∈ [80, 200]), built from the test split (3,191 of 3,384
test families have FastTree trees). All previously-reported reconstruction
benchmarks must be redone on those specs.

## Why kept (not deleted yet)

So the contamination story stays in git history and we can compare
"old (val) numbers vs new (test) numbers" if one wants to demonstrate
the size of the contamination effect. Once the new test-split numbers
are in place and any references to the old numbers in the paper are
purged, this directory can be removed wholesale.
