#!/usr/bin/env python3
"""Deterministic rational certificates for the comparisons in NOTES.md.

A polynomial is a tuple of coefficients in ascending order. For r = exp(h)
we represent the query x by z = exp(h*x). No transcendental function is
evaluated numerically. The power of log(r) in each integral is kept symbolic.
"""
from fractions import Fraction as F
from math import comb


def check(condition):
    if not condition:
        raise AssertionError("certificate failed")


def poly(*coeff):
    out = list(map(F, coeff)) or [F(0)]
    while len(out) > 1 and not out[-1]:
        out.pop()
    return tuple(out)


ZERO = poly(0)
ONE = poly(1)
X = poly(0, 1)


def add(*ps):
    n = max(map(len, ps))
    return poly(*(sum(p[i] for p in ps if i < len(p)) for i in range(n)))


def scale(a, p):
    return poly(*(a * x for x in p))


def mul(p, q):
    out = [F(0)] * (len(p) + len(q) - 1)
    for i, a in enumerate(p):
        for j, b in enumerate(q):
            out[i+j] += a*b
    return poly(*out)


def power(p, n):
    v = ONE
    for _ in range(n):
        v = mul(v, p)
    return v


def compose(p, q):
    v = ZERO
    for a in reversed(p):
        v = add(mul(v, q), poly(a))
    return v


def value(p, x):
    y = F(0)
    for a in reversed(p):
        y = x*y + a
    return y


def deriv(p):
    return poly(*(i*p[i] for i in range(1, len(p))))


def integral(p, a=F(0), b=F(1)):
    return sum(c*(b**i-a**i)/i for i, c in enumerate(p, 1))


def cardinal(nodes, s):
    v = ONE
    for t in nodes:
        if t != s:
            v = mul(v, scale(1/(s-t), poly(-t, 1)))
    check(all(value(v, t) == int(s == t) for t in nodes))
    return v


def bernstein(f, n):
    b = [scale(comb(n, k), mul(power(X, k), power(poly(1, -1), n-k)))
         for k in range(n+1)]
    check(add(*b) == ONE)
    check(all(integral(v) == F(1, n+1) for v in b))
    return add(*(scale(f(k), v) for k, v in enumerate(b)))


def check_correction():
    # Boundary target abs(x-1/2), three distinct points and one repeat.
    n = 8
    f = lambda u: abs(u-F(1, 2))
    samples = [f(F(k, n)) for k in range(n+1)]
    b = bernstein(samples.__getitem__, n)
    slopes = [n*(y-x) for x, y in zip(samples, samples[1:])]
    check(max(map(abs, slopes)) == 1)
    check(deriv(b) == bernstein(slopes.__getitem__, n-1))
    nodes = (F(0), F(1, 2), F(1))
    delta = add(*(scale(f(s)-value(b, s), cardinal(nodes, s)) for s in nodes))
    c = F(3, 5)
    witness = scale(c, add(b, delta))
    check(all(value(witness, s) == c*f(s) for s in nodes+(nodes[1],)))
    # The correction has affine derivative. Its maximum norm is at an endpoint.
    d = deriv(delta)
    check(len(d) <= 2)
    bound = c*(1+max(abs(value(d, u)) for u in (0, 1)))
    check(bound == F(297, 320) < 1)
    print(f"Bernstein n={n}, exact traces at scale {c}, derivative bound {bound}")
    return witness


def check_action(r, target, monotone):
    # R(u) on [0,1] becomes Q(z)=R((z-1)/(r-1))/r on [1,r].
    # In x-coordinates, G'(x)=log(r)*z*Q'(z) and dx=dz/(z*log(r)).
    a = 1/r
    u = poly(-1/(r-1), 1/(r-1))
    z = poly(1, r-1)
    qz = scale(a, compose(target, u))
    check(compose(qz, z) == scale(a, target))
    check(len(qz) <= len(target))
    check(deriv(qz) == scale(a/(r-1), compose(deriv(target), u)))
    # h = log(r) <= r-1. Therefore a*h*z/(r-1) <= a*r = 1.
    check(r > 1 and a*r == 1)
    if monotone:
        check(all(v >= 0 for v in deriv(target)))
    for q in ([1, 2, 4] if monotone else [2, 4]):
        # Integrate in z and bound log(r)^(q-1) symbolically by (r-1)^(q-1).
        coeff = integral(mul(power(X, q-1), power(deriv(qz), q)), F(1), r)
        upper = (r-1)**(q-1)*coeff
        original = integral(power(deriv(target), q))
        # Independent substitution into the u coordinate.
        alt = a**q * integral(mul(power(z, q-1), power(deriv(target), q)))
        check(0 <= upper == alt <= a*original <= 1)
    return qz


def check_losses(r, target, qz):
    # A discontinuous predictor using the initial label and equality tests.
    # Its queries are encoded as z, a bijective representation on [1,r].
    def predict(hist, z):
        if z == hist[0][0]:
            return hist[0][1]
        return hist[-1][1] + (F(2, 7) if z > hist[-1][0] else -F(1, 3))

    inputs = (F(1, 2), F(1), F(0), F(1, 2), F(1, 7), F(1), F(2, 3))
    hist, original = [], []
    for u in inputs:
        z = 1+(r-1)*u
        label = value(target, u)
        actual = value(qz, z)
        check(actual == label/r)
        if hist:
            mapped = [(1+(r-1)*v, y/r) for v, y in original]
            err_a = abs(predict(hist, z)-actual)
            err_b = abs(r*predict(mapped, z)-label)
            for p in [1, 2, 3]:
                check(err_a**p == (1/r)**p * err_b**p)
        hist.append((z, actual))
        original.append((u, label))


def check_positive_exponents():
    # Cardinal basis in the variable z=exp(x). No z^0 term is allowed.
    nodes = (F(1), F(5, 4), F(3, 2), F(2))
    basis = [mul(poly(0, 1/s), cardinal(nodes, s)) for s in nodes]
    check(all(p[0] == 0 for p in basis))
    check(all(value(p, t) == int(s == t) for s, p in zip(nodes, basis)
              for t in nodes))
    print("Positive integer dictionary, exact 4 by 4 cardinal matrix, zero constants")


def main():
    witness = check_correction()
    targets = [(poly(0, 1), True), (poly(10**8, 0, 0, F(1, 3)), True),
               (poly(-3, -1, 1), False), (witness, False)]
    ratios = (F(2), F(5, 4), F(10001, 10000))
    for r in ratios:
        for p, mono in targets:
            qz = check_action(r, p, mono)
            check_losses(r, p, qz)
        print(f"exp(h)={r}, 4 polynomial lifts, Jacobian integrals and causal loss scaling OK")
    check_positive_exponents()
    print("PASS. All finite identities and inequalities checked with rational arithmetic.")


if __name__ == "__main__":
    main()
