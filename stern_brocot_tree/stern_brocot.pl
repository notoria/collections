
pre_naive(Eps, Real, Fraction) :-
    nonvar(Eps), % TODO: better error
    Eps > 0,
    pre_(Eps, Real, 1, P, Q),
    Fraction is P rdiv Q.

pre_naive_(Eps, R, Q0, P, Q) :-
    P0 is round(R * Q0),
    Eps1 is abs(P0 / Q0 - R),
    (   Eps1 < Eps -> P = P0, Q = Q0
    ;   Q1 is Q0 + 1, pre_(Eps, R, Q1, P, Q)
    ).

stern_brocot(Eps, Real, Fraction) :-
    nonvar(Eps), % TODO: better error
    Eps > 0,
    Real > 0,
    Rn is Real - Eps,
    Rp is Real + Eps,
    stern_brocot_(Rn, Rp, 0/1, 1/0, P, Q),
    Fraction = P / Q.

stern_brocot_(Rn, Rp, A/B, C/D, P, Q) :-
    M0 is A + C,
    M1 is B + D,
    M is M0 / M1,
    (   M < Rn -> stern_brocot_(Rn, Rp, M0/M1, C/D, P, Q)
    ;   M > Rp -> stern_brocot_(Rn, Rp, A/B, M0/M1, P, Q)
    ;   P = M0, Q = M1
    ).
