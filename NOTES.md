# Proof of the exponential-sum conjecture

We use the real algebra convention in TARGET.md. Write F for the full class at a fixed q in [1,∞], P for its polynomials, E for its finite signed exponential sums. For q finite the budget is ∫|f′|^q ≤ 1. At infinity it is the 1-Lipschitz condition, equivalently the essential derivative bound for absolutely continuous functions. The separate strict-distance sentence in Xie §1.1 has a strict inequality even at x=y. We use the derivative definition. All the lower bounds below even use smooth targets with strict derivative budget, so imposing strict contraction between distinct inputs or a classical everywhere derivative bound gives the same endpoint value.

For every p>0 the online values satisfy opt_p(E) = opt_p(F), allowing infinity. The same equality holds at each prescribed finite horizon, with algorithms allowed to know that horizon. The proof for the unbounded game uses one strategy for all finite lengths.

## Polynomial benchmark, including the endpoint

Here is a self-contained route to the polynomial equality of Xie, Theorem 3.8. For continuous f take the degree-n Bernstein polynomial B_n f with coefficients f(k/n) in the Bernstein basis b_{n,k}(x) = binom(n,k) x^k (1-x)^{n-k}. It converges uniformly to f. Indeed it averages f(K/n) for a binomial K of mean nx and variance nx(1-x), so at distance at least δ from x the mass is at most 1/(4nδ²), and on the remaining points uniform continuity applies. For n≥1 direct differentiation gives
(B_n f)′ = Σ_{k=0}^{n-1} b_{n-1,k} d_k,
where d_k = n(f((k+1)/n)−f(k/n)). For absolutely continuous f these are cell averages of f′. For finite q≥1 Jensen first in the basis weights and then in each cell gives
∫ |(B_n f)′|^q ≤ (1/n) Σ_k |d_k|^q ≤ ∫ |f′|^q,
since each b_{n-1,k} integrates to 1/n by the elementary beta integral. At infinity |d_k|≤1 for f in F, hence the derivative bound also holds.

For a finite set S of distinct inputs, let L_s be the Lagrange cardinal polynomials on S. Correct B_n f by adding Σ_{s∈S} (f(s)−B_n f(s)) L_s. The correction has derivative bounded uniformly by ‖f−B_n f‖∞ Σ_s ‖L_s′‖∞, tending to zero with S fixed. For 0<c<1, scaling the corrected polynomial by c thus gives, for all sufficiently large n, a polynomial in P agreeing exactly with c f on S, with derivative norm strictly below 1 by the triangle inequality on the unit interval. The statement includes repeated queries by taking the set of distinct inputs.

Given any P learner A, a learner for F feeds A the same inputs and c times the past labels, returning A's prediction divided by c. For every f and finite input list, all the scaled labels are realized by one polynomial as above. Determinism gives exact predictions on that transcript, including the feedback on the unscored initial trial. Thus c^p opt_p(F) ≤ opt_p(P) by taking suprema and then infima. The algorithm uses neither S nor the interpolant. Let c increase to 1, using the inequality for any one c if the left value is infinite. The other direction follows by inclusion.

## Change of input coordinates

For h>0 put D=exp(h)−1, φ(x)=(exp(hx)−1)/D, a=exp(−h). The map is a strictly increasing bijection of [0,1] onto itself with derivative w(x)=h exp(hx)/D. Since D≥h, 0<a w(x)≤1 throughout, with strict upper bound because D>h. For any P-target polynomial R put G(x)=a R(φ(x)). Expansion gives a sum of exponentials with exponents 0,h,…,(deg R)h. In particular the degree-d comparison uses at most d+1 terms. For finite q≥1,
∫|G′(x)|^q dx = ∫ |R′(φ(x))|^q (a w(x))^q dx
≤ ∫ |R′(φ(x))|^q w(x) dx = ∫ |R′(u)|^q du.
Here (a w)^q ≤ a w ≤ w. The infinity bound follows directly by the chain rule. Thus G belongs to E.

Any E learner induces a P learner. On input u ask the E learner at φ⁻¹(u) and divide its prediction by a. Feed it a times the revealed label. This is a causal transformation of the full history. On every finite input sequence for R, the transformed sequence has target G, so the loss of the E learner there is exactly a^p times the simulated learner's loss. This gives exp(−hp) opt_p(P) ≤ opt_p(E). Let h decrease to zero and use E ⊆ F. In both simulations the quantifier over algorithms is unrestricted, no regularity of their response is used, and the transformations preserve length.

## Robustness to omitting the constant term

In fact even exponents in the fixed dictionary {1,2,…} suffice with unrestricted finite support. For any polynomial R, approximate H(z)=R(log z)/z on [1,e] in both value and derivative by polynomials Q_n. This follows by uniformly approximating the continuous H′ by polynomials and integrating from 1 with constant H(1). The functions exp(x)Q_n(exp x) converge to R in C¹ by the chain rule and boundedness of exp(x) there. To match R on any prescribed finite S add the residuals at s times
D_s(x) = exp(x−s) ∏_{t∈S, t≠s} (exp(x)−exp(t))/(exp(s)−exp(t)).
These cardinal functions use positive integer exponents only, and the correction tends to zero in C¹. Scaling by any c in (0,1) gives exact traces of cR within budget. Apply the polynomial-benchmark simulation with the positive-integer subclass as the learner class and P as its comparison class. This also removes any dependence on allowing exponent zero in the definition of sums. No fixed bound on the term count is assumed.
