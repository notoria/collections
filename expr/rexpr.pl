:- use_module(library(debug)).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).

expr(0) --> [_].
expr(N) -->
    { N #= N0 + 1, N0 #>= 0 },
    expr(N0),
    % ([=:=] ; [-] ; [','] ; [*] ; [**]),
    random([=:=, -, ',', *, **]),
    expr(N0).
expr(N) -->
    { N #= N0 + 1, N0 #>= 0 },
    % ([:-] ; [-]),
    random([:-, -]),
    expr(N0).
expr(N) -->
    { N #= N0 + 1, N0 #>= 0 },
    ['('], expr(N0), [')'].

random(Es) --> { random_one(Es, F) }, [F].

random_one([E|Es], F) :-
    random_one(Es, E, F), !.

random_one([], F, F).
random_one([E|Es], E0, F) :-
    repeat,
    phrase(random_ones([E0, E|Es]), [F0|Fs0]),
    random_one(Fs0, F0, F).

random_ones([]) --> [].
random_ones([E|Es]) --> { '$maybe' }, !, [E], random_ones(Es).
random_ones([_|Es]) --> random_ones(Es).
