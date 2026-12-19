#!/usr/bin/env bash
# Reproduces every number and figure in the paper (about 20-30 min on one CPU core).
set -e
bash scripts/download_urbanev.sh

echo "== Synthetic experiments (Sections 4-5) =="
(cd synthetic && python run.py && python run2.py && python theory.py \
   && python figs.py && python fig3b.py && python fig7.py)

echo "== Real-data experiments on UrbanEV (Section 6) =="
(cd real && python r1.py \
   && python r2.py 240 336 504 && python r2.py 888 1608 3091 && python merge_r2.py \
   && python r3.py && python r4a.py && python r4b.py && python r4c.py && python r4d.py \
   && python r5.py && python figs_real.py && python dpinit.py)

mkdir -p results/synthetic results/real results/figures
cp synthetic/*.json results/synthetic/ ; cp real/*.json results/real/
cp synthetic/figures/*.png results/figures/ 2>/dev/null || true
cp real/figures/*.png results/figures/ 2>/dev/null || true
echo "Done. JSON results are in results/, figures in results/figures/."
