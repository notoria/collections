:- module(lr, []).

% TODO: Polish this tool.

:- use_module(library(debug)).
:- use_module(library(between)).
:- use_module(library(charsio), [char_type/2, read_term_from_chars/2]).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
:- use_module(library(freeze)).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- use_module(library(reif)).


state(S0, S), [S] --> [S0].
state(S), [S] --> [S].

% seq([]) --> [].
% seq([S|Ss]) --> [S], seq(Ss).

graphic_token(_) --> ".", layout_char(_), !, { false }.
graphic_token(_) --> ".", end_line_comment_char(_), !, { false }.
graphic_token([C|Cs]) --> graphic_token_char(C), graphic_token_chars(Cs).

% Greedy.
graphic_token_chars([C|Cs]) --> graphic_token_char(C), graphic_token_chars(Cs).
graphic_token_chars([]) --> [].

graphic_token_char(C) --> graphic_char(C), !.
graphic_token_char(C) --> backslash_char(C), !.

graphic_char(C) --> [C], { member(C, "#$&*+-./:<=>?@^~"), ! }.

backslash_char('\\') --> "\\".

end_token("."), [C] --> end_char, layout_char(C), !.
end_token("."), [C] --> end_char, end_line_comment_char(C), !.
end_token(_) --> end_char, [_], !, { false }.
end_token(".") --> end_char.

layout_char(C) --> [C], { member(C, " \n\t"), ! }.

end_line_comment_char('%') --> "%".

end_char --> ".".

with_end_token([C|Cs]) --> skip_comment, [C], { \+ char_type(C, graphic_token) }, !,
    with_end_token(Cs).
with_end_token(Cs) --> skip_comment, graphic_token(Cs0), !, with_end_token(Cs1),
    { append(Cs0, Cs1, Cs) }.
with_end_token(Cs) --> skip_comment, end_token(Cs), !.

end_with_period(".") --> ['.', C], { \+ char_type(C, graphic_token) }.
end_with_period([S|Ss]) --> [S], end_with_period(Ss).
end_with_period(".") --> ".".

% Greedy.
ws --> [S], { member(S, " \n\t") }, !, ws.
ws --> [].

% Greedy.
skip_comment --> "%", ..., "\n", !, ws, skip_comment.
skip_comment --> "/*", ..., "*/", !, ws, skip_comment.
skip_comment --> ws.

... --> [].
... --> [_], ... .

:- use_module(library(format)).
:- use_module(library(lists)).

skip --> ws, skip_comment, ws.

terms(Ts) --> skip, terms_(Ts), skip.

terms_([]) --> [].
terms_([T|Ts]) --> skip, term(T), !, terms_(Ts).

% term(T) --> end_with_period(Cs),
term(T) --> with_end_token(Cs),
    {   catch(read_term_from_chars(Cs, T), E, false),
        (   nonvar(E) ->
            write([E, Cs]), nl,
            writeq(Cs), nl,
            false
        ;   true
        ),
        (   nonvar(T), T = :-(F) ->
            (   directive(F) -> true
            ;   true
            )
        ;   true
        )
    }.

directive(op(P, S, A)) :-
    op(P, S, A).
directive(use_module(M)) :-
    use_module(M).

unfold_comma(V) -->
    {   var(V),
        throw(error(instantiation_error, unfold_comma//1))
    }.
unfold_comma((A, B)) --> !, unfold_comma(A), unfold_comma(B).
unfold_comma(A) --> [A].

production_item((H --> B), i((H --> B), N)) :-
    phrase(unfold_comma(B), Bs),
    length(Bs, Bn),
    between(0, Bn, N).

productions_items(Ps, Is) :-
    findall(I, (member(P, Ps), production_item(P, I)), Is).

symbol(i((_ --> B), N0), X) :-
    phrase(unfold_comma(B), Bs),
    nth0(N0, Bs, X).

% m(_, Ls0, Ls) :-
%     Ls0 == Ls, !, false.
% m(L, [L|_], _).
% m(L, [_|Ls0], Ls) :-
%     m(L, Ls0, Ls).

cl(Is, Cs0, Cs) :-
    phrase(cl_(Is), [s([], Cs0)|_], [s(_, Cs)]).

cl_(Is) --> state(s(Cs0, Cs), s(Cs, [I|Cs])),
    {   Cs0 \= Cs,
        member(I0, Cs),
        symbol(I0, H),
        member(I, Is),
        I = i((H --> _), 0),
        \+ member(I, Cs)
    }, !,
    cl_(Is).
cl_(_) --> state(s(_, Cs0), s(Cs, Cs)),
    { reverse(Cs0, Cs) }.

closure(Is, Cs0, Cs) :-
    once(closure_(Is, [], Cs0, Cs)).

closure_(_Is, Cs, Cs, Cs).
closure_(Is, _, Cs0, Cs) :-
    closure_(Is, Cs0, Cs1),
    closure_(Is, Cs0, Cs1, Cs).

closure_(Is, Cs0, Cs) :-
    findall(
        Is0,
        (
            member(I0, Cs0),
            symbol(I0, H),
            findall(I1, (member(I1, Is), I1 = i((H --> _), 0)), Is0)
        ),
        Iss
    ),
    append(Iss, Cs1),
    append(Cs0, Cs1, Cs2),
    sort(Cs2, Cs).

% next([]) --> [].
% next([*, N|Ns]) --> [N, *], seq(Ns).
% next([N|Ns]) --> [N], next(Ns).

% closures(Is, ICss) :-
%     findall(I-Cs, (member(I, Is), closure(Is, [I], Cs)), ICss).

goto(Is, Is0, X, Cs) :-
    nonvar(X),
    findall(
        i(P, N),
        (member(I0, Is0), symbol(I0, X), i(P, N0) = I0, N is N0 + 1),
        Cs0
    ),
    closure(Is, Cs0, Cs).

dfa0(Ps, Is, G) :-
    productions_items(Ps, Is),
    [I0|_] = Is,
    closure(Is, [I0], Cs0),
    findall(Cs0-Cs, (member(I, Cs0), symbol(I, X), goto(Is, Cs0, X, Cs)), Css0),
    sort(Css0, Css),
    once(dfa0_(Is, [], Css, KVs0)),
    findall(Cs-[], member(_-Cs, KVs0), KVs1, KVs0),
    sort(KVs1, KVs),
    group_pairs_by_key(KVs, G).
    % findall(Cs, (member(I, Cs0), symbol(I, X), goto(Is, Cs0, X, Cs)), Css0),
    % sort(Css0, Css),
    % G = [Cs0-Css].

dfa0_(_, G, G, G).
dfa0_(Is, _, G0, G) :-
    findall(
        Css,
        (
            member(_-Cs0, G0),
            findall(
                Cs0-Cs,
                (member(I, Cs0), symbol(I, X), goto(Is, Cs0, X, Cs)),
                Css
            )
        ),
        Csss
    ),
    % write(->), nl,
    % maplist(portray_clause, G0), nl,
    %% maplist(portray_clause, Csss), nl,
    append(Csss, Css0),
    % maplist(portray_clause, Css0), nl,
    append(G0, Css0, Css),
    sort(Css, G1),
    dfa0_(Is, G0, G1, G).
