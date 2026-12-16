# Exact checks

[verify.py](verify.py) uses only integer arithmetic and Python's rational fractions. The [recorded output](verify.log) covers the following finite checks.

- A degree-eight Bernstein polynomial for the absolute-value cusp at $1/2$, corrected on three distinct nodes with a repeated query. Scaling by $3/5$ gives the derivative-norm bound $297/320$.
- Four target polynomials for each of three rational ratios $e^h=2,5/4,10001/10000$. The program uses $z=e^{hx}$ and keeps powers of the logarithm symbolic. It checks the polynomial identities, integral bounds for selected integer powers and the loss scaling for a discontinuous learner.
- An exact four-by-four cardinal interpolation matrix with no exponent-zero term.

These calculations do not prove the universal analytic statements; those arguments appear in the [paper](../paper/main.pdf).
