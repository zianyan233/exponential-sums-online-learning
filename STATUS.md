# Scope and verification

The [source question](https://raw.githubusercontent.com/mlresearch/v336/main/assets/xie26a/xie26a.pdf#page=13) concerns the **exponential-sum class** in the ordinary, exact-feedback model. We use arbitrary finite real linear combinations of real exponentials, in keeping with the source's subalgebra discussion. This is not a result with nonnegative coefficients only, a uniform term cap, noisy feedback or trigonometric polynomials. No claim of priority is made.

## Mathematical scope

- [Theorem 1](paper/main.pdf#page=1) covers all real $p>0$ and $1\le q\le\infty$, including infinite minimax values. It applies to a single deterministic learner evaluated over all finite horizons, or to each fixed horizon.
- The [source Theorem 3.8](https://raw.githubusercontent.com/mlresearch/v336/main/assets/xie26a/xie26a.pdf#page=11) establishes the polynomial benchmark. [Section 3](paper/main.pdf#page=3) proves the required form directly for every horizon set by Bernstein approximation and exact correction on the finite query set. [Section 4](paper/main.pdf#page=4) treats the fixed dictionary of positive integer rates.
- At infinity we use the Lipschitz class, or equivalently the essential derivative bound for absolutely continuous functions. The strict distance inequality printed in the [source definitions](https://raw.githubusercontent.com/mlresearch/v336/main/assets/xie26a/xie26a.pdf#page=2) cannot hold for equal inputs. The lower-bound witnesses have derivative norm strictly below one, so the conclusion also holds for strict contraction on distinct inputs.

## Formal scope

Lean 4.33.1 and Mathlib check the minimax comparison polynomial ≤ exponential ≤ full, and the conditional equality under a polynomial benchmark or scaled interpolation. The paper proves the interpolation step and the positive-integer extension. Exact rational tests supplement the proof.

[ExpTraces.lean](lean/ExpTraces.lean) is byte-identical to the [original proof source](https://github.com/zianyan233/exponential-sums-online-learning/blob/0e92ca6df348313355b5056e1a74edc9d5b95346/lean/ExpTraces.lean). The compiler and dependencies are now pinned to Lean 4.33.1 and [Mathlib v4.33.1](lean/lake-manifest.json) at `0df444a360eaa60ab8c11dca51a86af692955474`. The [audit module](lean/Probe.lean) contains the original thirteen probes. Their [output](lean/axioms.log) lists only `propext`, `Classical.choice` and `Quot.sound`. See the [proof map](lean/README.md) for the exact hypotheses.

## Reproduction

Run from the repository root with Bash, Python 3, Lean via Elan and a TeX installation including Latin Modern and microtype. Verify the file manifest before regenerating the PDF. The first cache download needs network access.

```bash
set -eo pipefail
sha256sum -c SHA256SUMS
python3 -IB verification/verify.py | diff -u verification/verify.log -
(cd lean && lake exe cache get Mathlib.Analysis.Calculus.Deriv.Polynomial \
  Mathlib.MeasureTheory.Integral.IntervalIntegral.IntegrationByParts \
  Mathlib.Analysis.SpecialFunctions.ExpDeriv Mathlib.Analysis.SpecialFunctions.Pow.Continuity \
  Mathlib.Topology.Instances.ENNReal.Lemmas Mathlib.Tactic.Linarith Mathlib.Tactic.Ring)
bash lean/verify.sh
(cd paper && pdflatex -no-shell-escape -halt-on-error main.tex && pdflatex -no-shell-escape -halt-on-error main.tex)
```

AI tools assisted research, writing, formalization and internal checks. This independent preprint has not been externally peer reviewed.
