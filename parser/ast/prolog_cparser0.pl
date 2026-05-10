:- module(parser, []).

:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

print --> state(s(Ts, Ss, CsVs)), { format("~q ~q ~q\n", [Ts, Ss, CsVs]) }.
print(Cs) -->
    state(s(Ts, Ss, CsVs)),
    { format("~s ~q ~q ~q\n", [Cs, Ts, Ss, CsVs]) }.


lookahead(T) --> state(s([T|_], _, _)).

shift --> state(s([name(Cs)|Ts], Ss, CsVs), s(Ts, [term(atom,A)|Ss], CsVs)),
    { atom_chars(A, Cs) }.
shift -->
    state(
        s([open_list,close_list|Ts], Ss, CsVs),
        s(Ts, [term(atom,[])|Ss], CsVs)
    ).
shift -->
    state(
        s([open_curly,close_curly|Ts], Ss, CsVs),
        s(Ts, [term(atom,{})|Ss], CsVs)
    ).
shift -->
    state(s([variable(Cs)|Ts], Ss, CsVs0), s(Ts, [term(variable,V)|Ss], CsVs)),
    { variable(Cs, CsVs0, V, CsVs) }.
shift -->
    state(
        s([integer(Cs)|Ts], [term(atom,-)|Ss], CsVs),
        s(Ts, [term(integer,N)|Ss], CsVs)
    ), !,
    { number_chars(N, [-|Cs]) }.
shift -->
    state(
        s([float_number(Cs)|Ts], [term(atom,-)|Ss], CsVs),
        s(Ts, [term(float,N)|Ss], CsVs)
    ), !,
    { number_chars(N, [-|Cs]) }.
shift -->
    state(
        s([integer(Cs)|Ts], Ss, CsVs),
        s(Ts, [term(integer,N)|Ss], CsVs)
    ),
    { number_chars(N, Cs) }.
shift -->
    state(
        s([float_number(Cs)|Ts], Ss, CsVs),
        s(Ts, [term(float,N)|Ss], CsVs)
    ),
    { number_chars(N, Cs) }.
% /*
shift -->
    state(
        s([open_ct|Ts], [term(atom,'.')|Ss], CsVs),
        s(Ts, [dot(0,[])|Ss], CsVs)
    ), !.
% */
shift -->
    state(
        s([open_ct|Ts], [term(atom,A)|Ss], CsVs),
        s(Ts, [compound(A,As,As)|Ss], CsVs)
    ), !.
shift --> state(s([open|Ts], Ss, CsVs), s(Ts, [open|Ss], CsVs)).
shift --> state(s([open_ct|Ts], Ss, CsVs), s(Ts, [open_ct|Ss], CsVs)).
% /*
shift -->
    state(
        s([close|Ts], [term(_,T),dot(0,[])|Ss], CsVs),
        s(Ts, [term(compound, '.'(T))|Ss], CsVs)
    ).
shift -->
    state(
        s([close|Ts], [term(_,T),dot(1,[A])|Ss], CsVs),
        s(Ts, [term(chars, [A|T])|Ss], CsVs)
    ).
shift -->
    state(
        s([close|Ts], [term(_,T),dot(N0,Cs0)|Ss], CsVs),
        s(Ts, [dot(N,Cs)|Ss], CsVs)
    ),
    { N0 > 1, N is N0-1, append(Cs0, T, Cs) }.
shift -->
    state(
        s([close|Ts], [dot(1,Cs)|Ss], CsVs),
        s(Ts, [term(chars,Cs)|Ss], CsVs)
    ).
shift -->
    state(
        s([close|Ts], [dot(N0,Cs)|Ss], CsVs),
        s(Ts, [dot(N,Cs)|Ss], CsVs)
    ),
    { N0 > 1, N is N0-1 }.
% */
shift -->
    state(
        s([close|Ts], [term(_,T0),compound(A,As,[T0])|Ss], CsVs),
        s(Ts, [term(compound,T)|Ss], CsVs)
    ),
    { T =.. [A|As] }.
shift -->
    state(
        s([close|Ts], [term(_,T),open|Ss], CsVs),
        s(Ts, [term(compound,T)|Ss], CsVs)
    ).
shift -->
    state(
        s([close|Ts], [term(_,T),open_ct|Ss], CsVs),
        s(Ts, [term(compound,T)|Ss], CsVs)
    ).
% /*
shift -->
    % Bad
    % state(
    %     s([comma|Ts], [term(atom,A),dot(N0,Cs0)|Ss], CsVs),
    %     s(Ts, [dot(N,Cs)|Ss], CsVs)
    % ),
    state(
        s([comma|Ts], [term(atom,A),dot(0,[])|Ss], CsVs),
        s(Ts, [dot(1,[A])|Ss], CsVs)
    ),
    { atom_length(A, 1) },
    reduce, !.
shift -->
    state(
        s([comma|Ts], [term(_,T),dot(0,[])|Ss], CsVs),
        s(Ts, [compound('.',[T|As],As)|Ss], CsVs)
    ).
shift -->
    state(
        s([comma|Ts], [term(_,T),dot(1,[A])|Ss], CsVs),
        s(Ts, [compound('.',[A,T|As],As)|Ss], CsVs)
    ).
shift -->
    state(
        s([comma|Ts], [term(_,T),dot(N0,Cs0)|Ss], CsVs),
        s(Ts, [compound('.',[A,T|As],As),dot(N,Cs)|Ss], CsVs)
    ),
    { N0 > 1, N is N0-1, append(Cs, [A], Cs0) }.
shift -->
    state(
        s([comma|Ts], [dot(1,[A|Cs])|Ss], CsVs),
        s(Ts, [compound('.',[A,Cs|As],As)|Ss], CsVs)
    ).
shift -->
    state(
        s([comma|Ts], [dot(N1,Cs0)|Ss], CsVs),
        s(Ts, [compound('.',[A,Cs|As],As),dot(N,Cs1)|Ss], CsVs)
    ),
    {   N1 > 1,
        N2 is N1-1,
        length(Cs1, N2),
        length(Cs0, N0),
        N is N0-N1,
        append(Cs1, [A|Cs], Cs0)
    }.
% */
shift -->
    state(
        s([comma|Ts], [term(_,T),compound(A,As0,[T|As])|Ss], CsVs),
        s(Ts, [compound(A,As0,As)|Ss], CsVs)
    ).

reduce -->
    state(
        s(Ts, [dot(N1,Cs1),dot(N0,Cs0)|Ss], CsVs),
        s(Ts, [dot(N,Cs)|Ss], CsVs)
    ),
    { Cs0 \= [], Cs1 \= [], append(Cs0, Cs1, Cs), N is N0+N1 }, !.
reduce --> [].



read_term -->
    print,
    lookahead(end), !,
    accept.
read_term -->
    shift, !,
    read_term.

accept --> state(s([end], [_], _)), !.
accept -->
    print("End"), { false }.
    % { throw(error(reduction(incomplete), read_term//0)) }.

variable("_", CsVs, _, CsVs) :- !.
variable(Cs, CsVs, V, CsVs) :-
    member(Cs-V, CsVs), !.
variable(Cs, CsVs, V, [Cs-V|CsVs]).

reverse([], As, As).
reverse([A|As0], As1, As) :-
    reverse(As0, [A|As1], As).

/*
name_stack(Cs, [], [atom(A)]) :-
    length(Cs, N),
    N > 1,
    atom_chars(A, Cs).
name_stack(Cs, , [atom(A)]) :-
    length(Cs, N),
    N > 1,
    atom_chars(A, Cs).
name_stack([C], [], [chars([C])]).
name_stack([C], [chars(Cs)|Ss], [chars([C|Cs])|Ss]).
% */
