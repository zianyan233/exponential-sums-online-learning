STATUS: SOLVED

# Exponential sums in the smooth online prediction game

**Source.** Weian (Andrew) Xie, [*Worst-case Error Bounds for Online Learning of Smooth Functions*](https://proceedings.mlr.press/v336/xie26a.html), COLT 2026, PMLR 336, 6858–6884, [§5, PDF p. 13](https://raw.githubusercontent.com/mlresearch/v336/main/assets/xie26a/xie26a.pdf#page=13), first unnumbered conjecture under “Other function classes and higher dimensions.” See [TARGET.md](TARGET.md) for the statement, deduplication and searches through December 15, 2026. No prior solution was located. The search cannot exclude unindexed work.

**Conclusion.** For every real $p>0$ and $1\le q\le\infty$, the optimal worst-case cumulative $p$-loss on finite signed real exponential sums in the unit derivative ball equals that on the whole ball, including infinite values. The term count is finite with no uniform cap. Even the positive integer dictionary suffices. The result holds with a free initial label and exact feedback, for all finite sequences and separately at each fixed horizon. The distinct trigonometric conjecture is outside this target.

**Suggested repository slug** — `exponential-sums-online-learning`

## Verification record

* [Paper](paper/main.pdf) and [proof notes](NOTES.md) give the complete argument. [Independent internal referee report](REVIEW.md) found no unresolved mathematical gaps.
* [Exact Python checks](verification/verify.py) passed. [Saved output](verification/verify.log) uses only deterministic rational arithmetic.
* [Lean core](lean/ExpTraces.lean) built with Lean 4.35.0 and Mathlib v4.35.0 at `56a005855ea17e0b0958f73ec801ae140b0a1679`. Zero errors and zero placeholders. The [audit](lean/Audit.lean) reports only `propext`, `Classical.choice`, and `Quot.sound` on all 13 declarations in [build.log](lean/build.log).
* The unconditional theorem `ExpTraces.sandwich` checks the lower comparison from polynomials to exponential sums and the upper comparison to the full class expressed via integrable primitives. It permits any set of horizons and infinite loss. `ExpTraces.minimax_eq` explicitly assumes the polynomial benchmark from Xie's Theorem 3.8, proved in §3 of this preprint for every horizon and endpoint. The alternative `minimax_of_interpolation` takes only scaled polynomial interpolation as input. The Bernstein argument and the positive-integer refinement are paper proofs.

## Reproduction

From the root, use the [README](README.md) cache command on a fresh checkout. The build wrapper acquires the shared WSL lock, runs Lake and the axiom audit, and refreshes `lean/build.log`.

```sh
python3 -I verification/verify.py | diff -u verification/verify.log -
./lean/check.sh
(cd paper && pdflatex -halt-on-error main.tex && pdflatex -halt-on-error main.tex)
```
