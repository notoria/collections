:- include("lexer").
:- include("parser").
:- library("format").
:- library("pio").
% :- include("wall_time").

% :- flag(occurs_check, false).


identity(X) --> [X].

time(G_0) :-
    wall_time(G_0).

test :-
    false,
    File = "lexer.pl",
    Os = [type(text)],
    phrase_from_file(token_eager(token_identity, Cs0), Os, File), !,
    phrase(tokens(Ts), Cs0, _),
    list_length(Ts, N),
    portray_clause(user_output, Ts),
    false.
test :-
    % File = "test0.pl",
    File = "parser.pl",
    Os = [type(text)],
    phrase_from_file(token_eager(token_identity, Cs0), Os, File), !,
    phrase(tokens(Ts0), Cs0, Cs),
    portray_clause(user_output, tokens-Cs),
    test_parser(Ts0, Ts),
    portray_clause(user_output, terms-Ts),
    false.

print_state(s(Ss,CsVs)) :-
    portray_clause(user_output, s(Ss,CsVs)).
print_state(s(Ts,Ss,CsVs)) :-
    print_state(Ts, Ss, CsVs).

print_state([], Ss, CsVs) :-
    portray_clause(user_output, s([],Ss,CsVs)).
print_state([T|_], Ss, CsVs) :-
    portray_clause(user_output, s([T],Ss,CsVs)).

test_parser(Ts0, Ts) :-
    \+ call_nth(parse(Es, Ss, Ts0, Ts1), 2),
    parse(Es, Ss, Ts0, Ts1), !,
    list_map(print_state, Ss),
    portray_clause(user_output, Es), nl,
    test_parser(Ts1, Ts).
test_parser(Ts, Ts).

parse(Es, Ts0, Ts) :-
    parse(Es, _, Ts0, Ts).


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
