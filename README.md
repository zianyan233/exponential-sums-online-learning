# Exponential sums attain the full minimax loss in online learning of smooth functions

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25554560.svg)](https://doi.org/10.5281/zenodo.25554560)

Yuanhongde Wang ([ORCID](https://orcid.org/0009-0002-0915-1481)) · Independent preprint · December 2026

[Paper](paper/main.pdf) · [LaTeX](paper/main.tex) · [Lean proof map](lean/README.md) · [Verification](STATUS.md) · [MIT license](LICENSE)

**Problem source:** [COLT 2026 · Xie, §5, exponential sums (PDF p. 13)](https://raw.githubusercontent.com/mlresearch/v336/main/assets/xie26a/xie26a.pdf#page=13), the first of two conjectures under “Other function classes and higher dimensions” in [Worst-case Error Bounds for Online Learning of Smooth Functions](https://proceedings.mlr.press/v336/xie26a.html). The second conjecture, on trigonometric polynomials, is separate and is not addressed here.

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

Lean 4.33.1 and Mathlib check the minimax comparison polynomial ≤ exponential ≤ full, and the conditional equality under a polynomial benchmark or scaled interpolation. The paper proves the interpolation step and the positive-integer extension. Exact rational tests supplement the proof.

COLT is the venue of the source problem, not of this preprint.

AI tools assisted research, writing, formalization and internal checks. This independent preprint has not been externally peer reviewed.
