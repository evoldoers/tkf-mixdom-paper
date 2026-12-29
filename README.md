# TKF-MixDom: experiments, analysis and results

The experiment drivers, the figure and table scripts, the fitted parameters and
the result files behind the TKF-MixDom papers.

This repository is the reproduction material the papers' data-availability
statements point to. It is developed directly, not generated from a private
tree, and the result files the papers quote are committed here rather than
attached to a release, so every number is traceable in the tree.

## What is here

| | |
|---|---|
| `python/experiments/` | the drivers and their result files |
| `python/experiments/figs/` | the figure and table scripts, `paper_tables.py` among them |
| `python/params/`, `python/pfam/` | the fitted parameters |
| `python/*.py` | fitting, counting and exploratory scripts |
| `scripts/` | corpus fetching, and the figure sync into the library repository |

## Running anything here

The library these scripts import is
[evoldoers/tkf-mixdom](https://github.com/evoldoers/tkf-mixdom). Install it
first, editable, so it resolves to a checkout and picks up its current state:

```bash
git clone https://github.com/evoldoers/tkf-mixdom.git
pip install -e tkf-mixdom/python
```

140 files here import `tkfmixdom` and only 29 put a path on `sys.path` first,
so without that install the rest fail.

Corpora are fetched, not committed: see
[evoldoers/bio-datasets](https://github.com/evoldoers/bio-datasets) for Pfam,
BAliBASE and OXBench. Some scripts read intermediates from a private S3 bucket,
named by `TKF_S3_BUCKET`; those intermediates are derived from the public
corpora, and the scripts that build them are here.

## Regenerating the paper's tables

```bash
python python/experiments/figs/paper_tables.py
```

It writes into the manuscript directory when one is present and into
`python/experiments/figs/paper1_out/` otherwise; `PAPER1_DIR` overrides both.
Every accuracy, likelihood and timing cell is read from a file committed here.

Two rows do not regenerate, and say `--` rather than a number: the MixFrag-S
F=2 and F=3 rows, whose `pathcond_mixfrags_F{2,3}_nobali_1620` scores are in
no committed file, and d1f1's three L-BFGS cells. The published tables carry
those values from runs whose outputs were not kept.

## Related

- [evoldoers/tkf-mixdom](https://github.com/evoldoers/tkf-mixdom) — the
  library, and the TKF-MixDom White Paper
- [evoldoers/tkf-dp](https://github.com/evoldoers/tkf-dp) and
  [evoldoers/tkf-dp-paper](https://github.com/evoldoers/tkf-dp-paper) — the
  companion TKF-DP library and its experiments
- [tkfdp.net](https://tkfdp.net/) — the papers and the typeset specifications

The manuscripts themselves are not here.

## License

MIT, as in the library. See [LICENSE](LICENSE).
