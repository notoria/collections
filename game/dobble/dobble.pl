% Math: https://www.petercollingridge.co.uk/blog/mathematics-toys-and-games/dobble/

% CLP(Z)
% :- use_module(library(debug)).
% :- use_module(library(clpz)).
% :- use_module(library(lists)).
% :- use_module(library(format)).
% :- use_module(library(pairs)).

% CLP(FD)
:- use_module(library(clpfd)).
chain_(O, Ns) :-
    chain(Ns, O).

dobble(S, N, Cs) :-
    length(_, S),
    S #> 0,
    M #= S^2-S+1,
    N in 1..M,
    labeling([min(N)], [N]),
    length(Cs, N),
    length(C0, S),
    Cs = [C0|_],
    maplist(same_length(C0), Cs),
    lex_chain(Cs),
    append(Cs, Vs),
    Vs ins 1..M,
    maplist(chain_(#<), Cs),
        findall(K, (K in 1..M, indomain(K)), Ks),
        same_length(Ks, Ps),
        same_length(Ks, Ws),
        Ws ins 0..S,
        pairs_keys_values(Ps, Ks, Ws),
        global_cardinality(Vs, Ps),
    connect_(S, Ks, Cs),
    % connect(S, Cs),
    true.

% CLP(Z)
connect(_, []).
connect(S, [C|Cs]) :-
    maplist(connect(S, C), Cs),
    connect(S, Cs).

connect(S, Ns0, Ns1) :-
    N #= 2*S-1,
    append(Ns0, Ns1, Ns),
    nvalue(N, Ns).

% CLP(FD)/CLP(Z)
connect_(_, _, []).
connect_(S, Ks, [C|Cs]) :-
    maplist(connect_(S, Ks, C), Cs),
    connect_(S, Ks, Cs).

connect_(S, Ks, Ns0, Ns1) :-
    N #= 2*S-1,
    append(Ns0, Ns1, Ns),
    same_length(Ks, Ps),
    same_length(Ks, Vs),
    Vs ins 0..2,
    pairs_keys_values(Ps, Ks, Vs),
    global_cardinality(Ns, Ps),
    N0 #= N-1,
    global_cardinality(Vs, [2-1,1-N0,0-_]).
