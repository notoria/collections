:- library("dcg").
:- library("list").


% Pure Prolog.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Transformation 1: Unfolding
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Transformation 2: Definition
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Transformation 3: Folding
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% TODO: remember the history.
folding(Ps0, H0, Ps) :-
    new_head(Ps0, H0, H),
    copy(H0-H, G0-G),
    findall(
        H-B,
        (list_element(Ps0, H0-B0), list_map(new_body(G0-G), B0, B)),
        Ps
    ).

% 'list_element/2:0'(E) :- head unification list_element("abc", E) => 'list_element/2:0'(a).
% 'list_element/2:0'(E) :- list_element([a|"bc"], E).
% 'list_element/2:0'(E) :- list_element([a|"bc"], E) -> list_element("bc", E) -> list_element([b|"c"], E).
% 'list_element/2:0'(E) :- list_element([c|[]], E).
% 'list_element/2:0'(E) :- E = a. % Head unification.
% 'list_element/2:0'(E) :- list_element("bc", E). % After head unification and the body.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Utils
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

nat(0).
nat(N) :-
    call_nth(repeat, N).

new_head(Ps, H0, H) :-
    term_variables(H0, Vs),
    list_length(Vs, Vn),
    term_functor(H0, A0/N0),
    atom_chars(A0, Cs0),
    '$integer_chars'(N0, Cs1),
    nat(N),
    '$integer_chars'(N, Cs2),
    list_append([Cs0,"/",Cs1,":",Cs2], Cs),
    atom_chars(A, Cs),
    % term_functor(H, A/Vn),
    H =.. [A|Vs],
    \+ list_element(Ps, H-_), !.

new_body(H0-H, G, H) :-
    % writeq([nb,H0-H,G]), nl,
    subsumes(H0, G),
    % subsumes(G, H0),
    G = H0,
    % term_variant(H0, G),
    !.
new_body(_, G, G).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

test :-
    % false,
    Ps0 = [
        list_element([E|_], E)-[],
        list_element([_|Es], E)-[list_element(Es, E)]
    ],
    folding(Ps0, list_element("abc", _), Ps),
    writeq(Ps), nl,
    false.
test :-
    % false,
    Ps0 = [
        list_map(G_1, [])-[],
        list_map(G_1, [E|Es])-[call(G_1, E),list_map(G_1, Es)]
    ],
    folding(Ps0, list_map(_, []), Ps),
    writeq(Ps), nl,
    false.
test :-
    % false,
    Ps0 = [
        list_map(G_1, [])-[],
        list_map(G_1, [E|Es])-[call(G_1, E),list_map(G_1, Es)]
    ],
    folding(Ps0, list_map(=(a), _), Ps),
    writeq(Ps), nl,
    false.
test :-
    % false,
    Ps0 = [
        list_foldl(G_3, [], S, S)-[],
        list_foldl(G_3, [E|Es], S0, S)-[call(G_3, E, S0, S1),list_foldl(G_3, Es, S1, S)]
    ],
    folding(Ps0, list_foldl(add, Fs, 0, N), Ps),
    writeq(Ps), nl,
    false.
test :-
    % false,
    Ps0 = [
        list_foldl(G_3, [], S, S)-[],
        list_foldl(G_3, [E|Es], S0, S)-[call(G_3, E, S0, S1),list_foldl(G_3, Es, S1, S)]
    ],
    folding(Ps0, list_foldl(add, Fs, N0, N), Ps),
    writeq(Ps), nl,
    false.
