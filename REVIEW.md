# Independent mathematical referee report

**Verdict — pass.** I found no unresolved mathematical gap in the proof in [NOTES.md](NOTES.md) for the first conjecture selected in [TARGET.md](TARGET.md). For the exact-feedback game and finite signed real exponential sums, the proof gives
$$
\operatorname{opt}_p(E_q)=\operatorname{opt}_p(F_q)
\quad(0<p<\infty,\ 1\le q\le\infty)
$$
as an equality in $[0,\infty]$. The fixed-horizon assertion and the stronger restriction to positive integer exponents also pass.

## Source and interpretation

I checked Weian (Andrew) Xie, [*Worst-case Error Bounds for Online Learning of Smooth Functions*](https://proceedings.mlr.press/v336/xie26a.html), COLT 2026, PMLR 336, 6858–6884, against the downloaded [proceedings PDF](https://raw.githubusercontent.com/mlresearch/v336/main/assets/xie26a/xie26a.pdf#page=13) and its text extraction. The SHA-256 digest matches the one recorded in TARGET.md. Page numbers below are local to the PDF.

* Section 5, p. 13, makes two conjectures in one sentence. The polynomial comparison immediately before it supports interpreting “not any easier” as equality of optimal worst-case loss. Section 3, Theorem 3.8, p. 11, concerns polynomials. The step from polynomials to exponentials requires a separate argument.
* Section 1.1, p. 2, specifies exact labels, a free initial trial, arbitrary finite input sequences and the infimum of worst-case loss over learners. I read learners as deterministic functions of the observed history and current input. The model contains no expectation or computational constraints. Section 1.1 uses $p\ge1$, while Theorems 1.3 and 3.8 use $p>0$. The proof handles both ranges.
* The paragraph in §5 discusses subalgebras without specifying coefficients, exponents or a term cap. Finite sums $\sum_j b_j e^{\lambda_j x}$ with real $b_j,\lambda_j$ and unrestricted finite support fit that context. The proof uses signed coefficients. It makes no assertion for positive coefficients only, a fixed term cap, or the second conjecture on trigonometric polynomials.

## Attempts to break the proof

**1. Saturated traces.** For $1<q\le\infty$, asking for labels $0,1$ at $0,1$ forces $f(x)=x$. For finite $q$ this follows from equality in Jensen for the strictly convex power of the absolute value applied to $f'$. At infinity it follows from the Lipschitz bound. No finite sum with distinct real exponents equals $x$ on the interval. The operator $\prod_j (d/dx-\lambda_j)$ annihilates the sum, but sends $x$ to a nonzero affine function if zero is absent and to a nonzero constant if zero is present. Thus exact realization of **unscaled** traces would fail. The proof correctly claims scaled realization or a scaled comparison with changed inputs, then takes limits only on game values.

**2. Derivative budget and interpolation.** For absolutely continuous $f$ in the unit derivative budget, the Bernstein derivative coefficients are the cell averages of $f'$. Jensen with the nonnegative basis weights, integration with each weight having mass $1/n$, and Jensen on each cell give $\|(B_n f)'\|_q\le1$, including $q=1$. The largest absolute cell average suffices at infinity. No convergence of derivatives of $B_n f$ is needed. For a fixed finite set $S$ of distinct queries the corrected, scaled polynomial has derivative norm at most
$$
c\left(1+\|f-B_n f\|_\infty\sum_{s\in S}\|L_s'\|_\infty\right).
$$
The sum may grow arbitrarily large for clustered queries, but is finite for each such $S$. Uniform convergence for the individual $f$ makes this bound strictly less than one for fixed $0<c<1$. This works for repeated queries, endpoints and arbitrarily large additive constants. The polynomial agrees with $cf$ exactly on the entire list.

**3. Change of inputs.** With $h>0$, $a=e^{-h}$ and $\phi(x)=(e^{hx}-1)/(e^h-1)$, both endpoints are fixed and $\phi$ is an increasing bijection. Writing $w=\phi'$, I obtain $\max aw=h/(e^h-1)<1$. For $G=aR\circ\phi$ and finite $q$,
$$
\int_0^1 |G'|^q
\le a\int_0^1 |R'(\phi(x))|^q w(x)\,dx
=a\int_0^1 |R'(u)|^q\,du.
$$
This retains the Jacobian and gives the correct factor even for $q=1$. At infinity $\|G'\|_\infty\le(\max aw)\|R'\|_\infty$. Substitution into a polynomial of degree at most $d$ produces only powers $0,\ldots,d$ of $e^{hx}$. Thus the claimed term count is valid.

**4. Causality and the order of extrema.** In either comparison fix a learner $A$ for the class being tested and a scale $b$ before any inputs arrive. The learner $B$ for the comparison class sends the input unchanged in the polynomial interpolation step and sends $\phi^{-1}(u)$ in the exponential step. It divides predictions by $b$ and scales revealed labels by $b$, including trial zero. Here $b=c$ or $a$, respectively. For every target and finite sequence there exists a single target in the tested class realizing every transformed label. This witness may depend on the full sequence. The learner never uses the witness. Induction on the transcript gives the same internal predictions from $A$ even for discontinuous decision rules.

Writing $U$ for the comparison class and $V$ for the class being tested, the resulting inequalities are
$$
b^p\operatorname{opt}_p(U)\le b^p L_p(B,U)\le L_p(A,V).
$$
Taking the infimum over $A$ is valid without an optimizer. Any positive $b$ transfers an infinite value, and $b\uparrow1$ handles finite values. Loss homogeneity is valid also for $0<p<1$. Both tested families lie in the full class, giving the required upper bounds. The construction works uniformly over lengths for each fixed learner and scale, so it also works when both sides are told a fixed horizon. There is no exchange of a horizon supremum with a learner infimum.

**5. No constant exponent.** For the integer dictionary, let $H(z)=R(\log z)/z$ on $[1,e]$. Integrating uniform polynomial approximations of $H'$ with the correct initial value gives $C^1$ approximation of $H$. Substitution $Q\mapsto e^xQ(e^x)$ preserves this convergence since the derivative is $e^xQ(e^x)+e^{2x}Q'(e^x)$. Each cardinal correction has a factor $e^x$ times a polynomial in $e^x$ and nonzero constant denominators for distinct points. Its coefficients may depend on the query set. The correction tends to zero in $C^1$ for fixed $S$, which suffices after scaling. This verifies that exponent zero can be omitted.

## Endpoint and scope of review

The strict distance inequality printed in §1.1 fails at equal inputs and excludes $x\mapsto x$ even on distinct inputs. The derivative definition for absolutely continuous functions with essential bound one gives the usual 1-Lipschitz class. The witnesses above are smooth with derivative norm strictly below one. Consequently the same lower bounds apply under an everywhere derivative bound or strict contraction on distinct inputs, and inclusion in the Lipschitz class supplies the upper bounds.

This report checks the mathematical proof and its relationship to Xie's stated problem. It does not certify literature priority, the Lean formalization, the verification script or subsequent packaging.
