# Locked target · Lane 09

Weian (Andrew) Xie, [*Worst-case Error Bounds for Online Learning of Smooth Functions*](https://proceedings.mlr.press/v336/xie26a.html), COLT 2026, PMLR 336, pp. 6858–6884. [Proceedings PDF](https://raw.githubusercontent.com/mlresearch/v336/main/assets/xie26a/xie26a.pdf#page=13), §5, “Other function classes and higher dimensions,” printed PDF p. 13, **first of two unnumbered conjectures**. The earlier [arXiv:2502.16388](https://arxiv.org/abs/2502.16388) also raises it in §5. The proceedings version governs.

> it is not any easier to learn sums of exponential functions in ℱq, or trigonometric polynomials in ℱq, than ℱq in general.

This is the verbatim conjecture clause after the colon, with subscripts flattened. The selected problem is **only the first** of the two conjectures. The author does not fix a dictionary or term count. In the real subalgebra setting of this paragraph, take finite sums of real exponentials with arbitrary real coefficients and real exponents.

## Quantifiers

Use §1.1 and the comparison in §3, Theorem 3.8. On [0,1], ℱq consists of absolutely continuous real functions with integral of |f′|^q at most 1, q real and at least 1. Include the §1.1 endpoint ℱ∞ with derivative bound 1. Write E_q for the exponential sums in ℱq. Determine whether opt_p(E_q) = opt_p(ℱq) for all these q and all real p > 0, covering both the §1.1 loss range p ≥ 1 and the full polynomial analogy. On every finite sequence x₀,…,xₘ the learner predicts before each true label is disclosed. Sum the p-th powers of absolute errors on rounds 1 through m, take the supremum over targets and finite sequences, and then the infimum over learners. Use exact feedback and extended values.

## Source and novelty check · 2026-12-15

* Proceedings PDF SHA-256 `8fedf093f16c34dde54ba91c79b31d9ca060a3dbe427620ebd23c6ed4dc67ed8`. Checked §§1.1, 1.3, 3 and 5. Section 3 settles the polynomial case.
* Checked all 122 entries in `../existing_repos.txt` and the six assigned exclusions. In particular, smoothed online classification with current/prefix protocols has a different game and target. None concerns this smooth-function minimax equality.
* Web and arXiv searches through the check date included the exact paper title, “2502.16388”, “online learning of smooth functions”, Xie, Geneson, exponential sums and trigonometric polynomials. [arXiv:2301.01434](https://arxiv.org/abs/2301.01434) is earlier work. [arXiv:2604.03525](https://arxiv.org/abs/2604.03525) cites Xie and studies the real line and loss weights, including exponential weights. It does not give this result.
* GitHub repository and README searches for “online learning of smooth functions”, “2502.16388”, and “exponential sums” together with “online learning” and Xie, plus web searches restricted to GitHub, turned up no solution. The broad conjunction found paper indexes only. No prior resolution located. Searches cannot certify absence of unindexed work or cover later dates in December.
