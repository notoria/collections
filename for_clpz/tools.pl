:- module(tools, [
    get_body/3,
    op(700, xfx, cis),
    op(700, xfx, cis_geq),
    op(700, xfx, cis_gt),
    op(700, xfx, cis_leq),
    op(700, xfx, cis_lt),
    op(1200, xfx, ++>),
    propagator_choice_construct/2]).

:- op(700, xfx, cis).
:- op(700, xfx, cis_geq).
:- op(700, xfx, cis_gt).
:- op(700, xfx, cis_leq).
:- op(700, xfx, cis_lt).
:- op(1200, xfx, ++>).
:- op(1200, xfx, -->).

:- use_module(library(charsio)).
:- use_module(library(dcgs)).
:- use_module(library(lists), [append/3, member/2]).
:- use_module(library(pio)).

... --> [] | [_], ... .

space --> [].
space --> [C], { char_type(C, whitespace) }, space.

seq([]) --> [].
seq([S|Ss]) --> [S], seq(Ss).

get_body(Chars, Head, Code) :-
    append(Head, _, Code0),
    append(_, Code0, Chars),
    append(Code, _, Code0),
    append(_, ['.'], Code).

propagator_choice_construct(Code, Construct) :-
    nonvar(Code),
    (   Code =.. [;, G1, G2] ->
        (   G1 =.. [->, G3, G4] ->
            member(G, [G3, G2, G4]),
            propagator_choice_construct(G, Construct),
            nonvar(Construct)
        ;   Construct = Code
        )
    ;   Code =.. [_|Gs],
        member(G, Gs),
        propagator_choice_construct(G, Construct),
        nonvar(Construct)
    ;   false % Code is a predicate with arity 0.
    ).

/*
:- use_module(library(charsio)).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(pio)).
:- use_module(tools).

run :-
    phrase_from_file((tools:..., "\n", tools:seq(Ss), ".\n", tools:...), '/tmp/clpz.pl'),
    get_body(Ss, "\nrun_propagator(pexpz(", Code),
    catch(read_term_from_chars(Code, Goal), E, true),
    write(Code), nl, nl,
    (   nonvar(E) -> write(E), nl, nl
    ;   write('Loaded'), nl, nl
    ),
    get_single_char(_),
    var(E), !,
    propagator_choice_construct(Goal, Construct),
    P =.. [:-, construct, Construct],
    portray_clause(P), nl, nl.
% */
