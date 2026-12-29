# Autonomous overnight plan — TKF paper finalization

Last updated: 2026-05-09 by Claude (self-paced /loop)

## Goal

Finish all sections of the TKF paper. Produce representative figures + tables.
Write discussion sections in LaTeX. Prefer running new experiments only when
they're informative; otherwise consolidate existing data into the paper.

## Section status

| § | Topic | Status | Remaining work |
|---|---|---|---|
| §1 | BDI Gillespie + L'Hôpital | DONE | nothing |
| §2 | TKF91/92 Gillespie vs FB | DONE | nothing |
| §3 | Maraschino on Pfam | DONE | nothing |
| §4 | Maraschino vs SVI-BW | DONE | nothing |
| §5 | VarAnc vs Fitch vs LG08 | DONE | nothing |
| §6 | svi-VarAnc refinement | PARTIAL | (a) variational-gap demo (requires GPU); (b) re-launch train run with paper-correct T=t per branch — will give +110% biased rates as honest demo |
| §7 | Cherry vs MSA comparison | PARTIAL | reconstruction benchmark (F1, SP/TC, LL) on test fams, depends on §6 |
| §8 | Mixture-of-TKF92 | DONE | nothing |
| §9 | Mixture-of-sites | PARTIAL | C=10 + C=20 done. Need: (a) C∈{1,2,3,4,6,8} sweep on same 5000-fam set; (b) compare exchangeabilities to LG4M / LG-CAT; (c) write up. |
| §10 | FSA K-sweep | RUNNING | GPU 0 doing BAliBase TKF92 + mixture-K20; need OxBench too; possibly TKF92+mix-substs combined |

## Pipelines currently running

- **GPU 0** (PID various): FSA TKF92 BAliBase pipeline, then mixture-K20.
- **GPU 1** (PID various): varanc reconstruction sweep on unified_short/long/hard/xhard test specs (Fitch + variational).

## Autonomous work order (when pipelines complete)

1. **Variational-gap demo** — run `experiments/run_variational_gap_demo.py`
   (write this script — 50 fams × {ext=0, 0.3, 0.6} × oracle vs BP).
   Generate the log-log scatter figure described in `frontmatter-tkf.tex`
   §6 TODO block. Save to `experiments/figures/variational_gap_*.pdf`.

2. **§9 C-sweep** — run `experiments/em_around_cherryml.py` for
   C ∈ {1, 2, 3, 4, 6, 8} on 5000 train fams. Each run ~10 min on GPU.

3. **§9 LG comparison** — extract LG4M / LG-CAT exchangeabilities from
   `tkfmixdom.jax.core.protein_gap40.py` or download canonical, compare
   to fitted §9 components by Pearson correlation.  Write up.

4. **§6 paper-correct run** — re-launch `run_tkf6_svi_varanc_pure_tkf92.py`
   with T=t (paper-correct) on Pfam train spec.  Honest +110% biased
   rates demonstrate the variational gap.

5. **§7 reconstruction benchmark** — run `varanc_presence_benchmark.py`
   on test set with both Cherry and MSA-refined params; report
   F1/SP/TC/LL deltas in §7 LaTeX.

6. **§10 OxBench TKF92 FSA** — adapt `fsa_tkf92_balibase.py` (single +
   mixture variants) to OxBench, mirroring `fsa_mixdom_pairhmm_oxbench.py`
   pattern.

7. **Discussion + conclusions** — update `frontmatter-tkf.tex` discussion
   subsections with: (a) the variational-gap finding, (b) cherry-trained
   vs MSA-refined comparison, (c) component interpretation for §8/§9
   mixtures, (d) FSA K-sweep summary.

8. **Compile + push** — run `tkf/build.sh`, fix any LaTeX errors,
   commit + push, repeat.

## Constraints (per user policy)

- **No MixDom work** before TKF paper is done.  Exception already used
  (the q-untie commit + the prominent T-warning).
- **No silent simplifications**: bias direction must be reported honestly.
- **Cast-iron evidence** before any new claim.
- Optimize for local hardware; chunk if OOM.

## Failure modes to expect + fallbacks

- **§9 C=8 may fail** if memory grows too much; chunk by reducing
  max-pairs-per-fam.
- **OxBench FSA may take hours**: timeout 4-6h, accept partial coverage.
- **§6 train run will be slow** at full 19850 fams; cap at 100 iters.

## Loop cadence

Self-paced (dynamic /loop).  Check pipeline state every ~25 min.
When a pipeline completes, immediately queue the next item.  No manual
intervention required.

## Preliminary tied vs untied F1 finding (n=80 of unified_short_test, 2026-05-09)

Tied (E, 2) and untied (E, L, 2) give **identical** F1 on all 80
completed families (mean 0.9863, median 0.9975, pairwise diff=0
across all 80). Both beat Fitch (mean 0.9852).

Hypothesis: Fitch-seeded init + ELBO plateau means Adam doesn't
exercise per-column flexibility on easy/medium Pfam families.
Need harder data (unified_hard_test, unified_xhard_test, BAliBase)
to see whether untied diverges. May confirm
feedback_varanc_tied_logits.md observation that on this kind of
data extra flexibility hurts (more params, harder to optimize)
without a corresponding benefit.


## §9 C-sweep — DONE (2026-05-09 01:48)

C ∈ {1, 2, 3, 4, 6, 8, 10, 20} all fit on 5000 train fams. Total ~25 min on GPU.

Top-3 weights:
- C= 1: [1.000]
- C= 2: [0.526, 0.474]
- C= 3: [0.390, 0.352, 0.258]
- C= 4: [0.340, 0.303, 0.211]
- C= 6: [0.238, 0.195, 0.167]
- C= 8: [0.293, 0.137, 0.128]
- C=10: [0.232, 0.122, 0.121]
- C=20: [0.193, 0.090, 0.067]

Smooth diversification — top component shrinks from 100% (C=1) to 19%
(C=20). Worth paper figure: weight distribution per C, BIC/AIC for
component-count selection, top-component (S, π) interpretation
vs LG4M / LG-CAT canonical exchangeabilities.

## §6 unified_short_test reconstruction — DONE (2026-05-09 01:18)

200 families. F1 means:
- fitch:           0.9785
- varanc (tied):   0.9793
- varanc_untied:   0.9794

Tied vs untied negligibly different on this dataset (mean diff < 0.001).
Both beat Fitch by ~0.001. Untied has slight edge on per-family wins
(e.g. PF16681: untied 0.937 vs tied 0.930) but on average the extra
flexibility doesn't move the needle on this dataset.

Currently running: unified_long_test 3-way comparison.


## §6 unified_long_test reconstruction — DONE (2026-05-09 02:22)

200 families. F1 means:
- fitch:           0.971
- varanc (tied):   0.9689
- varanc_untied:   0.9691
Median: 0.9831 (tied) vs 0.9844 (untied). Untied has +0.0013 median edge.

## §6 unified_hard_test reconstruction — DONE (2026-05-09 03:02)

141 families (some skipped). F1 means:
- varanc (tied):   0.9252
- varanc_untied:   0.9263

**On harder data, untied edge widens**: tied=0.9252, untied=0.9263 (+0.0011 mean,
median 0.9423 vs 0.9439, +0.0016).  Worth noting in the §6 writeup.

Currently running: unified_xhard_test 3-way comparison.

## §6 paper-correct train run — DONE (timed out at biased fixed point, 2026-05-10 03:14)

T = t per branch (paper-correct, demonstrates variational gap honestly).
Cherry warm-start λ=0.030 → iter 1 λ=0.276 (9×) → iter 50 λ=0.858 (29×) →
iter 85 λ=1.032 (35×). **Process hit the 50,000s timeout at iter 85** of 100,
but rates plateaued: iter 75 → 85 only moved λ by 3% (1.00 → 1.03), confirming
arrival at the biased fixed point. Iter 85 numbers are now the headline
λ=1.03, μ=1.11, ext=0.85 (~35× cherry warm-start) cited in §6 / §7 LaTeX.
Pfam pickle is `pfam/tkf92_svi_varanc_pure_train.npz.iter_ckpt.npz` (the
final `_train.npz` was not written because of the timeout).


## §10 FSA mixture-K20 BAliBase: INFEASIBLE on local 11GB GPU (2026-05-09 04:58)

Tried 5 chunking configurations:
- v1: pair-chunk=8, k-chunk=1 (default)              → OOM 5.63GB on BB11018
- v2: pair-chunk=4, k-chunk=1                        → OOM 5.63GB on BB11018
- v3: pair-chunk=2, k-chunk=1, skip BB11018,BB50002  → OOM 3.21GB on BB11031
- v4: pair-chunk=1, k-chunk=1, skip 4 hardest        → OOM (CUDA graph) on BB50014
- v5: pair-chunk=1, k-chunk=1, skip 9 hardest        → OOM (CUBIN) on BB40036 (only 5 seqs!)

The K=20 components × per-pair WFST × per-edge q just does not fit
in 11 GB after JIT compilation overhead for any chunk size.  Defer to
AWS GPU (A100, 40GB+) or fit a smaller K mixture (K∈{4,8}).

§10 single-component TKF92 BAliBase result (already in JSON):
  SP mean = 0.7772, median = 0.8511 ; TC = 0.6235 / 0.7364
  120 fams, 953s total.

OxBench TKF92 single: needs proper script (drafted then removed due
to MSA-reconstruction bug).  Defer.

