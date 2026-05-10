:- module(scm, []).

:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(charsio)).
:- use_module(library(format)).
:- use_module(library(lists)).

% (a)
% (a (b (c)) (d))
% (a b: (c))

ws --> " ", ws.
ws --> [].


name([]) --> [].
name([C|Cs]) --> [C], { char_type(C, alnum) }, name(Cs).


func(F) -->
    "(",
    name(Cs),
    ws,
    args(Args),
    ")",
    {   atom_chars(A, Cs),
        F =.. [A|Args]
    }.

args([]) --> [].
args([A|As]) --> func(A), ws, args(As).
args([N:A|As]) --> name(N0), ":", ws, func(A), ws, args(As),
    {   atom_chars(N, N0)
    }.




subterms(T, T).
subterms(T0, T) :-
    nonvar(T0),
    T0 =.. [_|Ts],
    element(Ts, T1),
    subterm(T1, T).
    % each(subterms(T), Ts). % Wrong.

each(G, [X|_]) :-
    call(G, X).
each(G, [_|Xs]) :-
    each(G, Xs).

element([A|_], A).
element([_|As], A) :-
    element(As, A).
