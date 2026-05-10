/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Formula
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- include("bdd").
% :- op( 600, xfx, <=>).
:- op( 600, xfy, =>).
:- op( 500, yfx, /\).
:- op( 500, yfx, \/).
:- op( 200,  fy, -).
:- op( 200,  fy, +).

fml(-V, S, S) -->
    [V].
fml(+V, S, S) -->
    [V].
fml(F0/\F1, S0, S) -->
    { succ(S1, S0) },
    fml(F0, S1, S2),
    fml(F1, S2, S).
fml(F0\/F1, S0, S) -->
    { succ(S1, S0) },
    fml(F0, S1, S2),
    fml(F1, S2, S).
% fml(F0=>F1, S0, S) -->
%     { succ(S1, S0) },
%     fml(F0, S1, S2),
%     fml(F1, S2, S).
% fml(F0<=>F1, S0, S) -->
%     { succ(S1, S0) },
%     fml(F0, S1, S2),
%     fml(F1, S2, S).

fml_generate(S, F) :-
    phrase(fml(F, S, 0), Vs),
    bindings(Vs).

fml_to_bdd(E, _) :-
    \+ ground(E), !,
    throw(error(instantiation_error,fml_to_bdd/2)).
fml_to_bdd(E, D) :-
    '@fml_to_bdd'(E, D).

'@fml_to_bdd'(0, 0).
'@fml_to_bdd'(1, 1).
'@fml_to_bdd'(-(V), if(V,0,1)).
'@fml_to_bdd'(+(V), if(V,1,0)).
'@fml_to_bdd'(E0/\E1, D) :-
    '@fml_to_bdd'(E0, D0),
    '@fml_to_bdd'(E1, D1),
    bdd_conjunction(D0, D1, D).
'@fml_to_bdd'(E0\/E1, D) :-
    '@fml_to_bdd'(E0, D0),
    '@fml_to_bdd'(E1, D1),
    bdd_disjunction(D0, D1, D).
'@fml_to_bdd'(E0=>E1, D) :-
    '@fml_to_bdd'(E0, D0),
    '@fml_to_bdd'(E1, D1),
    bdd_negation(D0, D2),
    bdd_disjunction(D2, D1, D).
% Extension.
% '@fml_to_bdd'(\E0, D) :-
%     '@fml_to_bdd'(E0, D0),
%     bdd_negation(D0, D).
% '@fml_to_bdd'(E0<=>E1, D) :-
%     '@fml_to_bdd'(E0, D0),
%     '@fml_to_bdd'(E1, D1),
%     '@fml_to_bdd'((\E0\/E1)/\(\E1\/E0), D),
%     bdd_apply(eqv, D0, D1, D2),
%     if_(dif(D,D2), throw(bdd(D,D2)), true).

fml_from_bdd(D, E) :-
    cnf_from_bdd(D, E).

'@@cnf_ior'(L, S, S\/L).

'@@cnf_and'(C, S, S/\C).

'@cnf_ior'([L|Ls], C) :-
    list_foldl('@@cnf_ior', Ls, L, C).

'@cnf_and'([C|Cs], E) :-
    list_foldl('@@cnf_and', Cs, C, E).

'@cnf_to_fml'(Lss, E) :-
    list_map('@cnf_ior', Lss, Cs),
    '@cnf_and'(Cs, E).

'@cnf_noname1'(L0, T0, T) -->
    [L],
    {   L0 =.. [N,V0],
        L =.. [N,V],
        if_(avlt_member(T0, V0), T = T0, avlt_insert(V0, _, T0, T)),
        avlt_search(T, V0, V)
    }.

'@cnf_noname0'(Ls0, T0, T) -->
    [Ls],
    { phrase(foldl('@cnf_noname1', Ls0, T0, T), Ls) }.

'@cnf_from_bdd'(0) --> [].
'@cnf_from_bdd'(if(V,D0,D1)) -->
    [L],
    {   list_element([(-)-D0,(+)-D1], N-D),
        L =.. [N,V]
    },
    '@cnf_from_bdd'(D).

cnf_from_bdd(D, E) :-
    findall(Ls, phrase('@cnf_from_bdd'(D), Ls), Cs0),
    % list_reversed(Cs0, Cs1),
    avlt_empty(T), phrase(foldl('@cnf_noname0', Cs0, T, _), Cs),
    '@cnf_to_fml'(Cs, E).

