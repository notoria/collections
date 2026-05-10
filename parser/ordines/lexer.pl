identifier([], S, []) -->
    [identifier(S)].
identifier([C|Cs], S, S0) -->
    if_(list_member("abcdefghijklmnopqrstuvwxyz", C),
        ({ [C|S1] = S0 }, identifier(Cs, S, S1)),
        ({ S0 = [] }, [identifier(S)], token([C|Cs]))
    ).
