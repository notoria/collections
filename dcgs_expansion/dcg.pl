:- module(dcg, [op(1105, xfy, '|'), phrase/2, phrase/3]).

:- use_module(library(error)).
:- use_module(library(lists), [append/3]).

phrase(GRBody, S0) :-
    phrase(GRBody, S0, []).

phrase(GRBody, S0, S) :-
    (   var(GRBody) ->
        throw(error(instantiation_error, phrase/3))
    ;   dcg_contr(GRBody) ->
        phrase_(GRBody, S0, S)
    ;   functor(GRBody, _, _) ->
        call(GRBody, S0, S)
    ;   throw(error(type_error(callable, GRBody), phrase/3)
    ).

phrase_([], S, S).
phrase_(!, S, S).
phrase_((A, B), S, S) :-
    phrase(A, S0, S1), phrase(B, S0, S1).
