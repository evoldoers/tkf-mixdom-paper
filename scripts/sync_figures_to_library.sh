#!/usr/bin/env bash
# Regenerate the figures the white paper builds against, and put them where it
# reads them from.
#
# The white paper lives in the library repository; the scripts that draw its
# two figures live here, with the experiments. That is the only file that has
# to cross between the two repositories, so this is the whole of what the old
# publish-and-scrub machinery is replaced by.
#
# Exactly two figures are involved. Both were traced from the white paper's
# own \input list rather than guessed: nothing else reachable from it resolves
# through a generated file.
#
#   tex/pfam_closedform.pdf     <- python/scratch_ggi_pfam_closedform.py
#   tex/pfam_flow_1param.png    <- python/experiments/pfam_flow_1param.py
#
# Both honour TKF_FIGURE_OUT, which is set below. Neither did before: one wrote
# to a directory deleted in December 2026 and so could not have run since, and
# the other wrote to /tmp, which is why the committed copies got there by hand.
#
# Usage:  scripts/sync_figures_to_library.sh [path-to-library-checkout]
# Default library checkout: ../tkf-mixdom relative to this repository.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LIB="${1:-$(cd "$HERE/.." && pwd)/tkf-mixdom}"

if [ ! -d "$LIB/tex" ]; then
  echo "error: no tex/ under $LIB" >&2
  echo "       pass the library checkout as the first argument" >&2
  exit 1
fi

OUT="$LIB/tex"
echo "regenerating into $OUT"

export TKF_FIGURE_OUT="$OUT"
export PYTHONPATH="$LIB/python:${PYTHONPATH:-}"

cd "$HERE/python"
python3 scratch_ggi_pfam_closedform.py
python3 experiments/pfam_flow_1param.py

cd "$LIB"
if git diff --quiet -- tex/; then
  echo "no change: the figures already match"
  exit 0
fi

git -C "$LIB" diff --stat -- tex/
cat <<'MSG'

The figures changed. Review the diff, then commit in the library repository:

    cd <library> && git add tex/ && git commit
MSG
