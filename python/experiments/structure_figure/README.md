# Figure 7: indel rates imputed onto structures

Rebuilds the structure panels and the rate-vs-position track of
`molbiolevol-paper/paper1-baumwelch/figures/mixdom_structures.pdf`.

`./run.sh [msa-dir]` runs the whole chain. Everything that decides what the
figure looks like lives in `config.json`: the model, the annotation-JSON
suffix, the track key, the palette, the spectrum range, the per-job mmCIF
source, image size and the camera.

## The chain

1. **`paint.py`** reads `<job>_<model><suffix>.json` from the annotation
   tool (`experiments/msa_indel_posterior.py --toplevel`) and writes the
   per-residue rate into the B-factor column of `ms_<job>_<model><suffix>.pdb`,
   transferring the query track onto each structure's own sequence by
   pairwise alignment.
2. **`render.py`** paints and ray-traces one panel per job under PyMOL.
3. **`compose.py`** lays the panels out with a colour bar and the track.

## The camera

This is the part that was not reproducible the first time and is the reason
this directory exists. `render.py` prefers a stored 18-float
`view_matrix` per job. When that field is null it falls back to PyMOL's
`orient` plus the job's `turns`, then writes the resulting matrix back into
`config.json`. So the first run after a change records the camera and every
run after that reproduces it exactly, which `orient` alone does not, since
it moves whenever the structure or the selection changes. `--reorient`
forces a fresh derivation.

## Secondary structure

`extract_ss.py <cif> <chain> <out.json>` pulls helix and strand spans
out of the depositor's `_struct_conf` and `_struct_sheet_range` records
and writes them to `<job>_ss.json`, which `spike_track.py` draws as a
cartoon beneath the rate curve: helices as coils, strands as arrows.
Author numbering is used, because that is the track's x axis. For spike
it is Wuhan-Hu-1 numbering, checked against D614, K417 and N501. The
spans are committed, so redrawing the figure needs no mmCIF.

## Requirements, and what bites

`paint.py` needs `gemmi` and `mafft`; `render.py` needs `pymol` on PATH.

PyMOL's script runner rebinds `__file__` to the pymol package, so
`render.py` takes its own directory from `STRUCTFIG_DIR`, which `run.sh`
exports, and puts it on `sys.path` so `palettes` imports. Running
`pymol -cq render.py` without that variable fails looking for
`config.json` inside the pymol package.

If Homebrew will not install PyMOL because a dependency has no bottle
for the platform and starts a source build, the pymol bottle itself may
still be in `~/Library/Caches/Homebrew/downloads`. PyMOL's `_cmd`
extension links only libpng, freetype, glew and netcdf at run time, not
boost, so an unrelocated bottle can be made to work by rewriting the
`@@HOMEBREW_PREFIX@@` placeholders in its Mach-O load commands with
`install_name_tool` and re-signing with `codesign -f -s -`.

`track_key` must name a per-residue track in the annotation JSON, which
is `indel`. `column_rate` is per alignment column and is longer, so
`paint.py` stops on a length assertion rather than mapping it wrongly.

## Where the alignment comes from

**Unrecorded, and being redone.** This is the one step of the chain whose
command was never written down, and the four panels in the published figure
were computed from files that no longer exist: each result JSON names its input
as `<scratch>/msa/<job>.md2.aln.fa` in a session scratch directory on a Mac,
which has since been cleaned. Nothing here regenerates them, and the saved
results carry no sequence names: every array in the annotation JSON is per
alignment column, per query residue, or per domain type, so which 32 of the 50
homologues were used cannot be read back out.

Three things need filling in. Please replace each `TODO` with the command
actually run, not a reconstruction, and commit the alignments beside the
`.fa` files:

1. **How 32 sequences were chosen from the 50 in `msa/<job>.fa`.**
   TODO. `QUERY` is record 0 of all four files and is one of the 32, so taking
   the first 32 is a coherent guess, but it is a guess.
2. **The command that aligned them**, writing `msa/<job>.md2.aln.fa`.
   TODO, **including which model did it**, which nothing here records. The
   paper uses d2f1 throughout for alignment, so that is the likely answer, but
   it is not written down anywhere in this directory.
3. **The `msa_indel_posterior.py --toplevel` command line** that turned the
   alignment into `msa/<job>_d5f1_corr.json`.
   TODO. This step is the one whose model *is* recorded: every result's
   `params` field names `mixdom_d5f1.npz`.

The figure therefore spans both halves of the library's documented split, and
the two steps take different models: d2f1 is what paper 1 recommends for
alignment, d5f1 what it recommends for imputing rates to colour by, because
d5f1 resolves more than two rate regimes. An earlier version of this section
read `config.json`'s `"model": "d5f1"` as naming the aligner. It does not:
`run.sh` passes it to `paint.py`, which uses it only to build the filename
`<job>_<model><suffix>.json`, so it selects an annotation JSON and says nothing
about how the alignment was made.

A candidate for (1) and (2) is checkable before it is scored, because the
committed results pin the alignment width and the partition function. The
`d5f1.npz` card inside the library is unchanged, so a candidate can be matched
against these with the old model first, which separates the choice of
sequences from the choice of model instead of varying both at once:

| panel  | n_seqs | n_cols | n_query_residues | log_Z                |
|--------|--------|--------|------------------|----------------------|
| spike  | 32     | 1347   | 1273             | -10003.791407077224  |
| ha     | 32     | 568    | 566              | -4772.210096479729   |
| env    | 32     | 988    | 856              | -21367.287208830221  |
| capsid | 32     | 557    | 500              | -7848.239785281451   |

`log_Z` equals `log_Z_backward` to the last digit in all four, so these are
converged values rather than rounded ones, and `n_cols` alone rules a candidate
out without scoring it.

## Inputs not kept here

The mmCIF files (about 55 MB) are public and are not committed; `run.sh`
gives the fetch command.

The annotation JSONs **are** committed, in `msa/`, along with the 50 unaligned
homologues per panel. This section said they were not; they went in with
92cb4db and `paint.py` reads them from there, which is why the figure redraws
without rerunning the posterior.

## Credit

Structure graphics use PyMOL (Schrodinger, LLC), originally written by
Warren L. DeLano. Cite it in anything that uses these figures.
