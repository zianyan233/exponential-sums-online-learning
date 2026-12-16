# Formal proof map

The code uses the [exact-feedback game](https://raw.githubusercontent.com/mlresearch/v336/main/assets/xie26a/xie26a.pdf#page=2). The point type is the closed unit interval. A learner reads the newest observation first in its history. Reversing a finite history merely re-encodes it. Trial zero is given to the learner without loss. `H` fixes the allowed lengths before taking the infimum over learners. The value lies in the extended nonnegative reals.

| Paper | Lean | Scope |
| --- | --- | --- |
| §1 | [`loss`, `risk`, `opt`](ExpTraces.lean#L25-L45) | No restriction on the decision rule; use $H=\mathbb N$ for the original game. |
| §2, Lemma 2 | [`loss_transform`, `opt_transfer`, `opt_limit`](ExpTraces.lean#L48-L107) | Exact label rescaling on each finite history; no continuity assumption on learners. |
| §2, Proposition 3 | [`lift_is_sum` through `lift_budget`](ExpTraces.lean#L187-L249) | Existence of the exponential sum and non-increase of the budget. The sharper factor and degree bound in the paper are not separate formal conclusions. |
| §2, comparison | [`polynomial_le_exponential`, `sums_subset`, `sandwich`](ExpTraces.lean#L252-L312) | Unconditional polynomial ≤ exponential ≤ full comparison. |
| §3 | [`minimax_eq`, `minimax_of_interpolation`](ExpTraces.lean#L316-L330) | Conditional on the polynomial benchmark, or on exact scaled interpolation for every finite list. The paper proves the latter. |
| §4 | [Paper](../paper/main.pdf#page=4) | The restriction to positive integer rates is a paper proof only. |

The [budget](ExpTraces.lean#L168-L185) uses `some r` for finite $r\ge1$ and `none` for the uniform norm. The [full class](ExpTraces.lean#L270-L276) consists of primitives of integrable densities with the stated budget. In one dimension this is the classical absolutely continuous class by the fundamental theorem for absolutely continuous functions. A density essentially bounded by one admits a representative bounded by one everywhere. This classical identification is not itself formalized. The finite sum with zero terms is also represented by one term with coefficient zero.

The [replay](verify.py) compiles both source modules from scratch, one at a time, using Lean’s standard `--setup` argument. The modules use ordinary imports; the compiler needs public declarations, not private or editor data. The replay lists public compiled files and the unchanged intermediate code along the normal search path. It does not replace the source imports, inject plugins or modify proof checking. Warnings count as errors. The output must match all thirteen [axiom reports](axioms.log). A standard `lake build` is also available for the library.

See [reproduction instructions](../STATUS.md).
