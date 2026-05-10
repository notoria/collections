:- library("dcg").
:- library("list").
:- include("blc").

half0(En, Bss) :-
    I = "0010",
    K = "0000110",
    S = "00000001011110100111010",
    phrase(blc_expr(Zero), "000010"),
    phrase(blc_expr(One), "00000111010"),
    phrase(blc_expr(Two), "0000011100111010"),
    list_length(Bss, En),
    phrase(g([I,K,S]), Bss),
    % writeq(Bss), nl, '$stream_flush'(user_output),
    % phrase(blc_lazy(blc_any, Bss), Bs),
    list_append(Bss, Bs),
    % writeq(Bs), nl, '$stream_flush'(user_output),
    phrase(blc_expr(E0), Bs),
    blc_type(E0, _),
    \+ (
        list_element(
            [   Two-One,
                One-Zero,
                Zero-Zero
            ],
            N2-N
        ),
        \+ call_by(name, a(E0,N2), N)
    ).

half(En, E0) :-
    phrase(blc_expr(I), "0010"),
    phrase(blc_expr(K), "0000110"),
    phrase(blc_expr(S), "00000001011110100111010"),
    phrase(blc_expr(Zero), "000010"),
    phrase(blc_expr(One), "00000111010"),
    phrase(blc_expr(Two), "0000011100111010"),
    call_nth(tree(E0, En, 0), Nth),
    % Very slow: 9-1860,9-1874,10-1860
    % Incomplete: 9-1874, 9-1876, 9-1879, 9-1997, 10-1874, 10-1876, 10-1879, 10-1997
    Nth @> 4291,
    writeq(En-Nth), nl, '$stream_flush'(user_output),
    term_variables(E0, Vs),
    list_map(list_element([I,K,S]), Vs),
    % writeq(Bss), nl, '$stream_flush'(user_output),
    % phrase(blc_lazy(blc_any, Bss), Bs),
    % writeq(Bs), nl, '$stream_flush'(user_output),
    blc_type(E0, _),
    \+ (
        list_element(
            [   Two-One,
                One-Zero,
                Zero-Zero
            ],
            N2-N
        ),
        \+ call_by(name, a(E0,N2), N)
    ).

g(Es) --> { list_element(Es, E) }, [E].
g(Es) --> ["01"], g(Es), g(Es).

tree(_, S, S).
tree(a(E,A), S0, S) :-
    succ(S1, S0),
    list_foldl(tree, [E,A], S1, S).

ski_test :-
    between(10, 64, N),
    % call_nth(repeat, N),
    writeq(N), nl, '$stream_flush'(user_output),
    half(N, T),
    phrase(print(T), Cs),
    list_map(write, Cs), nl, '$stream_flush'(user_output),
    false.
