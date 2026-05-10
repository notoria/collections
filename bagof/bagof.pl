:- library("list").
:- library("format").

%?- bagof(A, '$list_element'([a-Z,b-Y,a-0,b-0], A-B), Es).
%?- bagof(A, B^'$list_element'([a-Z,b-Y,a-0,b-0], A-B), Es).
%?- bagof(A, Z^'$list_element'([a-Z,b-Y,a-0,b-0], A-B), Es).
%?- bagof(A, Y^'$list_element'([a-Z,b-Y,a-0,b-0], A-B), Es).

bagof(T, VsG, Es) :-
    '$unique_variables'(T, Vs0),
    '@bagof_vgoal'(VsG, Vs1, G),
    '$unique_variables'(VsG, Vs2),
    list_append(Vs0, Vs1, Vs3), '$uniques'(Vs3, Vs4),
    '@bagof_diff'(Vs4, Vs2, Vs),
    findall(Vs-T, G, Es0),
    list_map(term_arg0(0), Es0, Tss0),
    '@bagof_variables'(Tss0),
    % '@bagof_variants'(Tss0),
    '$uniques'(Tss0, Tss),
    % '$sort'(@<, Tss0, Tss), % Alternative deduplicate.
    list_element(Tss, Vs),
    '@bagof_select'(Vs, Es0, Es1),
    Es = Es1.

'@bagof_select'(_, [], []).
'@bagof_select'(Vs0, [Vs-_|Es0], Es) :-
    Vs0 \== Vs, !,
    '@bagof_select'(Vs0, Es0, Es).
'@bagof_select'(Vs0, [_-E|Es0], [E|Es]) :-
    '@bagof_select'(Vs0, Es0, Es).

'@bagof_variables'(Tss) :-
    list_map('$unique_variables', Tss, Vss),
    list_map('@bagof_variable'(_), Vss).

'@bagof_variable'(Ws, Vs) :-
    list_append(Vs, _, Ws).

'@bagof_variants'([]).
'@bagof_variants'([T0|Ts]) :-
    list_element(Ts, T),
    variant(T0, T),
    !,
    T0 = T,
    '@bagof_variants'(Ts).
'@bagof_variants'([_|Ts]) :-
    '@bagof_variants'(Ts).

'@bagof_vgoal'(VsG, Vs, G) :-
    '@@bagof_vgoal'(VsG, Vs, G), !.

'@@bagof_vgoal'(G0, Vs, G) :-
    \+ subsumes(_^_, G0), !,
    Vs = [],
    G = G0.
'@@bagof_vgoal'(V^VsG, [V|Vs], G) :-
    '@@bagof_vgoal'(VsG, Vs, G).

% diff(Bs, As, Cs) :-
%     diff_(As, Bs, Cs0),
%     Cs = Cs0.
% 
% diff_([], Bs, []).
% diff_([A|As], Bs, Cs) :-
%     list_element(Bs, B), A == B, !,
%     diff_(As, Bs, Cs).
% diff_([A|As], Bs, [A|Cs]) :-
%     diff_(As, Bs, Cs).

% S = S0\T
'@bagof_diff'(T, S0, S) :-
    % '$uniques'(T, T),
    list_append(T, S0, S1),
    '$uniques'(S1, S2),
    list_append(T, S, S2).


setof(T, VsG, Es) :-
    % bagof(T, VsG, Es0),
    '$unique_variables'(T, Vs0),
    '@bagof_vgoal'(VsG, Vs1, G),
    '$unique_variables'(VsG, Vs2),
    list_append(Vs0, Vs1, Vs3), '$uniques'(Vs3, Vs4),
    '@bagof_diff'(Vs4, Vs2, Vs),
    findall(Vs-T, G, Es0),
    list_map(term_arg0(0), Es0, Tss0),
    '@bagof_variables'(Tss0),
    % '@bagof_variants'(Tss0),
    '$uniques'(Es0, Es1),
    '$uniques'(Tss0, Tss),
    % '$sort'(@<, Tss0, Tss), % Alternative deduplicate.
    list_element(Tss, Vs),
    '@bagof_select'(Vs, Es1, Es2),
    Es = Es2.
