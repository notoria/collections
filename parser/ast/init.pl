:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- use_module(library(pio)).
:- use_module(library(format)).
:- use_module(lexer).
% :- use_module(parser).
:- use_module(prolog_parser9).

% :- use_module(lr_one).

%?- phrase(lexer:read_term(Ts), "a, b."), phrase(parser:read_term, [s(Ts, [], [])], [S]).

/*
:- use_module(library(atts)).
:- use_module(library(clpz)).

:- op(700, xfx, cis).
:- op(700, xfx, cis_geq).
:- op(700, xfx, cis_gt).
:- op(700, xfx, cis_leq).
:- op(700, xfx, cis_lt).
:- op(1200, xfx, ++>).
:- op(800, xfx, =>).


test :-
    phrase_from_file(seq(Cs), '/tmp/clpz.pl'), !,
    phrase(clauses(Ts0), Cs),
    pairs_keys_values(Ts0, Ts, _),
    maplist(portray_clause, Ts).

clauses([]) --> [].
clauses([T-CsVs|Ts]) -->
    lexer:read_term(Tokens0),
    { copy_term(Tokens0, Tokens) },
    { format("Tokens: ~q\n", [Tokens]) },
    {   phrase(
            parser:read_term,
            [s(Tokens, [], [])|_],
            [s(_, [xterm(_, _, _, T)], CsVs)]
        )
    },
    lexer:layout_text_sequence, !,
    clauses(Ts).

execute_directive(T) :-
    nonvar(T),
    T = :-(F),
    directive(F), !.
execute_directive(_).

directive(op(P, S, A)) :-
    op(P, S, A).
directive(use_module(M)) :-
    use_module(M).

% */
