:- module(inferences, [inferences0/1,inferences1/1,inferences/1]).

:- use_module(library(iso_ext)).
:- use_module(library(format)).


count_inferences(G_0, _) :-
    '$inference_count'(I0),
    '$store_global_var'(inferences, I0),
    call(G_0),
    '$fail'.
count_inferences(_, C) :-
    '$inference_count'(I),
    '$fetch_global_var'(inferences, I0),
    C is I-I0-1.


:- meta_predicate(inferences0(0)).

inferences0(G_0) :-
    '$inference_count'(I0),
    '$store_global_var'(inferences, I0),
    '@inferences0'(G_0).
inferences0(_) :-
    '$inference_count'(I),
    '$fetch_global_var'(inferences, I0),
    C is I-I0-2,
    format("   % Inferences: ~d\n", [C]).

'@inferences0'(G_0) :-
    call(G_0),
    '$inference_count'(I),
    inferences0_reset,
    '$fetch_global_var'(inferences, I0),
    C is I-I0-1,
    format("   % Inferences: ~d\n", [C]).

inferences0_reset.
inferences0_reset :-
    '$inference_count'(I),
    '$store_global_var'(inferences, I),
    false.


:- meta_predicate(inferences1(0)).

inferences1(G_0) :-
    '$inference_count'(I0),
    '$store_global_var'(inferences, I0),
    call_cleanup('@inferences1_call'(G_0, Ret), '@inferences1_cleanup'(Ret)).

'@inferences1_call'(G_0, true) :-
    call(G_0),
    '$inference_count'(I),
    '@inferences1_reset',
    '$fetch_global_var'(inferences, I0),
    C is I-I0-4,
    format("   % Inferences: ~d\n", [C]).

'@inferences1_cleanup'(false) :- !,
    '$inference_count'(I),
    '$fetch_global_var'(inferences, I0),
    C is I-I0-4,
    format("   % Inferences: ~d\n", [C]).
'@inferences1_cleanup'( true).

'@inferences1_reset'.
'@inferences1_reset' :-
    '$inference_count'(I0),
    I is I0-2,
    '$store_global_var'(inferences, I),
    false.


:- meta_predicate(inferences(0)).

inferences(G_0) :-
    '$inference_count'(I0),
    '$store_global_var'(inferences, I0),
    '@inferences'(G_0).

'@inferences'(G_0) :-
    call_cleanup(
        inferences_call(G_0, Succeed),
        inferences_cleanup(Succeed, Done)
    ),
    '$inference_count'(I),
    (   Done = false
    ->  inferences_reset
    ;   !
    ),
    '$fetch_global_var'(inferences, I0),
    C is I-I0-1,
    format(user_error, "   % Inferences: ~d\n", [C]).

inferences_call(G_0, true) :-
    '$fetch_global_var'(inferences, I0),
    I is I0+5,
    '$store_global_var'(inferences, I),
    call(G_0).

inferences_cleanup(false, true) :- !,
    '$inference_count'(I),
    '$fetch_global_var'(inferences, I0),
    C is I-I0-1,
    format(user_error, "   % Inferences: ~d\n", [C]).
inferences_cleanup(true, true) :-
    '$fetch_global_var'(inferences, I0),
    I is I0+1,
    '$store_global_var'(inferences, I).

inferences_reset.
inferences_reset :-
    '$inference_count'(I),
    '$store_global_var'(inferences, I),
    false.

