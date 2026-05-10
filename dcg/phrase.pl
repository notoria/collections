phrase(NT, S0) :-
    phrase(NT, S0, []).

phrase(NT, _, _) :-
    variable(NT), !,
    throw(error(instantiation_error,phrase/3)).
phrase(NT, S0, S) :-
    catch(dcg_body(NT, S0, S, G), error(E,_), throw(error(E,phrase/3))), !,
    call(G).

% phrase_to_stream(NT, Stream) :-
%     phrase(NT, Cs),
%     % '$put_chars'(Stream, Cs).
%     map(put_char(Stream), Cs).
% 
% phrase_from_stream(NT, Stream) :-
%     '$get_chars'(Stream, _, Cs, []),
%     phrase(NT, Cs).

/*
phrase_(NT, _, _) :-
    '$variable'(NT), !,
    throw(error(instantiation_error,phrase/3)).
phrase_(NT, S0, S) :-
    phrase_constr(NT), !,
    call(NT, S0, S).
phrase_([], S, S).
phrase_([L|Ls], S0, S) :-
    S0 = [L|S1],
    phrase_(Ls, S1, S).
phrase_(!, S, S).
phrase_((A,B), S0, S) :-
    % foldl(phrase_, [A,B], S0, S).
    phrase_(A, S0, S1),
    phrase_(B, S1, S).
phrase_((A->B;_), S0, S) :-
    phrase_(A, S0, S1), !,
    phrase_(B, S1, S).
phrase_((A;_B), S0, S) :-
    \+ subsumes_term((_->_), A),
    phrase_(A, S0, S).
phrase_((_A;B), S0, S) :-
    phrase_(B, S0, S).
phrase_((A->B), S0, S) :-
    phrase_(A, S0, S1), !,
    phrase_(B, S1, S).
phrase_(call(NT), S0, S) :-
    phrase_(NT, S0, S).

phrase_constr([]).
phrase_constr([_|_]).
phrase_constr(!).
phrase_constr((_,_)).
phrase_constr((_;_)).
phrase_constr((_->_)).
phrase_constr(call(_)).

% rule(phrase([], S0, S), S0 = S).
% rule(phrase([A|As], S0, S), S0 = List) :-
%     '$skip_max_list'(_, _, [A|As], Zs),
%     Zs == [], !,
%     append([A|As], S, List).
rule(phrase(V, S0, S), phrase(V, S0, S)) :-
    var(V), !.
rule(phrase(As, S0, S), S0 = List) :-
    '$skip_max_list'(_, _, As, Zs),
    Zs == [], !,
    append(As, S, List).
rule(phrase([_|_], _, _), throw(error(instantiation_error, phrase/3))).
% rule(phrase(!, S0, S), (!, S0 = S)).
rule(phrase((A, B), S0, S), (phrase(A, S0, S1), phrase(B, S1, S))).
rule(phrase((A ; B), S0, S), (phrase(A, S0, S) ; phrase(B, S0, S))).
rule(phrase((A -> B), S0, S), (phrase(A, S0, S1) -> phrase(B, S1, S))).
rule(phrase(call(D), S0, S), phrase(D, S0, S)).

rule_constr((_, _)).
rule_constr((_ ; _)).
rule_constr((_ -> _)).

expand_phrase(T0, T) :-
    rule_constr(T0),
    T0 =.. [A,B0,B1],
    expand_phrase(B0, C0),
    expand_phrase(B1, C1), !,
    T =.. [A,C0,C1].
expand_phrase(T0, T) :-
    rule(T0, T1), !,
    expand_phrase(T1, T).
expand_phrase(T, T).
%*/
