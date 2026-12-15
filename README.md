# Exponential sums attain the full minimax loss in online learning of smooth functions

[Preprint (PDF)](paper/main.pdf) · [LaTeX](paper/main.tex) · [Source question](TARGET.md) · [Referee report](REVIEW.md) · [Verification status](STATUS.md)

This preprint answers the exponential-sum conjecture in [Weian (Andrew) Xie, COLT 2026, §5, PDF p. 13](https://raw.githubusercontent.com/mlresearch/v336/main/assets/xie26a/xie26a.pdf#page=13).

Let $\mathcal F_q$ contain the absolutely continuous functions on $[0,1]$ with $\|f'\|_q\le 1$. For every real $p>0$ and $1\le q\le\infty$,

$$
\operatorname{opt}_p(\mathcal I_q)
=\operatorname{opt}_p(\mathcal E_q)
=\operatorname{opt}_p(\mathcal F_q).
$$

Here $\mathcal E_q$ consists of finite sums of real exponentials in $\mathcal F_q$, with signed real coefficients and no fixed term cap. Even the subclass $\mathcal I_q$ using only $e^x,e^{2x},\ldots$ suffices. The equality holds at each finite horizon and for one learner evaluated over all finite sequences. The first feedback label is free.

## Why exact feedback is possible

A degree-$d$ polynomial $R$ becomes a sum of at most $d+1$ exponentials under the substitution

$$
G(x)=e^{-h}R\left(\frac{e^{hx}-1}{e^h-1}\right),\qquad h>0.
$$

This preserves the derivative budget. Applying the inverse input map and rescaling labels gives a learner the exact feedback for $G$. The loss changes by the factor $e^{-hp}$, which tends to one. Section 3 supplies a direct proof of Xie's polynomial benchmark. Section 4 treats positive integer exponents and explains why matching labels at full scale can fail.

## Verification

[Lean 4.35.0 and Mathlib](lean/ExpTraces.lean) check the simulation with arbitrary history-dependent learners, the derivative and integral estimates, and the unconditional comparison between the polynomial, exponential and full games. The Lean equality theorem takes the polynomial benchmark as an explicit hypothesis. The paper proves that benchmark and the fixed positive-integer extension. See the [build and axiom audit](lean/build.log).

[Python](verification/verify.py) checks exact finite examples with rational arithmetic. The tests cover changes of variables, repeated inputs, a discontinuous learner, Bernstein correction and interpolation using positive integer exponents. The expected output is in [verify.log](verification/verify.log).

Run from the repository root. The committed Lake manifest pins the dependencies. The cache command can be skipped if the corresponding artifacts are already available.

```sh
python3 -I verification/verify.py | diff -u verification/verify.log -
./lean/locked lake exe cache get Mathlib.Analysis.Calculus.Deriv.Polynomial \
  Mathlib.MeasureTheory.Integral.IntervalIntegral.IntegrationByParts \
  Mathlib.Analysis.SpecialFunctions.ExpDeriv Mathlib.Analysis.SpecialFunctions.Pow.Continuity \
  Mathlib.Topology.Instances.ENNReal.Lemmas Mathlib.Tactic.Linarith Mathlib.Tactic.Ring
./lean/check.sh
(cd paper && pdflatex -halt-on-error main.tex && pdflatex -halt-on-error main.tex)
```

Yuanhongde Wang (zianyan233), December 2026. AI assistance was used for research, drafting, formalization and independent internal review. The referee report is an internal check. This preprint has no external peer-review claim.
