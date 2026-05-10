:- library("dcg").
:- library("list").
:- library("format").


% S = S0 \ T
diff(T, S0, S) :-
    list_append(T, S0, S1),
    '$uniques'(S1, S2), % S2 = T union S0
    list_append(T, S, S2). % S = S2 \ T

% S = T inter S0
inter(T, S0, S) :-
    list_append(S0, T, S1),
    '$singles'(S1, S2), % S2 = T symdiff S0
    diff(S2, S1, S). % S = (S0 union T) \ (T symdiff S0)

% S = T union S0
union(T, S0, S) :-
    list_append(S0, T, S1),
    '$uniques'(S1, S).

identity(E) --> [E].

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).


term_body(T, G) :-
    variable(T), !,
    G = call(T).
term_body(T, G) :-
    atom(T), !,
    G = T.
term_body((T0,T), (G0,G)) :-
    !,
    term_body(T0, G0),
    term_body(T, G).
term_body((T0;T), (G0;G)) :-
    !,
    term_body(T0, G0),
    term_body(T, G).
term_body((T0->T), (G0->G)) :-
    !,
    term_body(T0, G0),
    term_body(T, G).
term_body(T, G) :-
    compound(T), !,
    G = T.
term_body(T, _) :-
    throw(error(type_error(callable,T),call/1)).

% ?- G = !, call((G = !, (G, false ; true))).
% ?- G = !, call(((G = !, (G, false ; true)) -> true)).

% ((G0->G1;G2);G3) not equivalent to (G0->G1;(G2;G3))

% [a(...) :- (G0;G1)] -> [(a(...) :- G0),(a(...) :- G1)]

% [a(...) :- (G0->G1;G2)] -> [(a(...) :- G0,!,G1),(a(...) :- G2)]

% '@transform0'(G0, G) --> { variable(G0), !, G = G0 }.
% '@transform0'(G, _) -->
%     { variable(G), throw(error(instantiation_error,transform0//3)) }.
'@transform0'((G0;G1), H) --> !, [(H:-G0;G1)].
'@transform0'((G0->G1), H) --> !, [(H:-G0->G1)].
'@transform0'((G0,G1), (G2,G3)) --> !,
    '@transform0'(G0, G2),
    '@transform0'(G1, G3).
'@transform0'(G, G) --> [].

'@transform0'((H:-G)) -->
    { phrase(unfold_disjunction(G), Gs) },
    map('@@transform0'(H), Gs).

'@@transform0'(N0, Vs0, (H:-G), S0, S) -->
    {   succ(S0, S),
        '$unique_variables'(G, Vs1),
        inter(Vs0, Vs1, Vs),
        atom_chars(N0, Cs0),
        number_chars(S0, Cs1),
        list_append([Cs0,"$",Cs1], Cs),
        atom_chars(N, Cs),
        H =.. [N|Vs]
    },
    '@transform0'((H:-G)).

'@@transform0'(H, (G0->G1)) --> !, [(H:-G0,!,G1)].
'@@transform0'(H, G) --> [(H:-G)].

transform0(N0, (H:-G0), S0, S) -->
    {   phrase('@transform0'(G0, G), Cs0),
        C = (H:-G),
        '$unique_variables'(C, Vs),
        phrase(foldl('@@transform0'(N0, Vs), Cs0, S0, S), Cs)
    },
    [C-Cs].

% '@@transform0'(H, (G0->G1), S0, S) :-
%     !,
%     S0 = [(H:-G0,!,G1)|S].
% '@@transform0'(H, G, [(H:-G)|S], S).

transformer(_, [], [], S, S).
transformer(N, [C0|Cs0], Cs, S0, S) :-
    phrase(foldl(transform0(N), [C0|Cs0], S0, S1), CCs),
    list_map(term_arg0(0), CCs, Cs1),
    list_map(term_arg0(1), CCs, Css),
    list_append(Css, Cs2),
    transformer(N, Cs2, Cs3, S1, S),
    list_append(Cs3, Cs1, Cs).

% TODO: loader0 (nothing, very simple), loader1 (hand-written), loader2 (generated)
test_transform :-
    % false,
    C = (a :- b0, ((d0 ; d4) -> (d0 ; d1) ; c2 -> d0 -> d1 ; c3 -> c4), b1),
    Cs0 = [C],
    N = '$a',
    % phrase(transform0(N, C, 0, _), Cs),
    transformer(N, Cs0, Cs, 0, _),
    list_map(portray_clause(user_output), Cs0),
    list_map(portray_clause(user_output), Cs),
    false.
test_transform :-
    % false,
    C0 = (a(_,B) :- (b(B, C) -> c(C, D) ; d(D)), e(D, _)),
    C1 = (a(_,B) :- e(B, C), (b(C, D) -> c(D, _) ; d(D))),
    Cs0 = [C0,C1],
    N = '$a',
    transformer(N, Cs0, Cs, 0, _),
    portray_clause(user_output, 0),
    list_map(portray_clause(user_output), Cs0),
    portray_clause(user_output, 1),
    list_map(portray_clause(user_output),  Cs),
    false.


% transform1((H:-G), c(H,C,Gs)) :-
%     phrase(unfold_conjunction(G), Gs),
%     findall(_, has_cut(G), C).

unfold_conjunction(G) -->
    { \+ subsumes((_,_), G) }, !, [G].
unfold_conjunction((G0,G1)) -->
    unfold_conjunction(G0), unfold_conjunction(G1).

unfold_disjunction(G) -->
    { \+ subsumes((_;_), G) }, !, [G].
unfold_disjunction((G0;G1)) -->
    unfold_disjunction(G0), unfold_disjunction(G1).

has_cut(!).
has_cut((G,_)) :-
    has_cut(G).
has_cut((_,G)) :-
    has_cut(G).
has_cut((G;_)) :-
    has_cut(G).
has_cut((_;G)) :-
    has_cut(G).
has_cut((_->G)) :-
    has_cut(G).

transform2(c(H,C,Gs0), c(H,C,Gs)) :-
    phrase(map('@transform2'(C), Gs0), Gs).

'@transform2'([C], !) --> !, [cut(C)].
'@transform2'(_, G) --> [call(G)].


intersection(Vs0, Vs1, Vs) :-
    term_variables(Vs0+Vs1, Ws01),
    list_append(Vs0, Ws1, Ws01),
    term_variables(Ws1+Vs1, Ws2),
    list_append(Ws1, Vs, Ws2).

% process(Gs0, Gs) :-
%     phrase((seq(Hs0), [(G0;G1)], seq(Hs)), Gs0),
%     term_variables(Hs0+Hs, Vs0),
%     term_variables(G0+G1, Vs1),
%     % list_append(Vs0, Vs1, Vs2),
%     intersection(Vs0, Vs1, Vs),
%     % term_variables(Vs0+Vs1, Ws0),
%     % list_append(Vs0, Vs2, Ws0),
%     % term_variables(Vs2+Vs1, Ws1),
%     % list_append(Vs2, Vs, Ws1),
%     phrase((seq(Hs0), [(H0;H1)], seq(Hs)), Gs).

