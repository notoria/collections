:- library("list").


list_member([], _, false).
list_member([E|Es], E0, T) :-
    if_(E=E0, T = true, list_member(Es, E0, T)).

'@word'(C, [C|Cs]) :-
    word(Cs).

word(Cs) :-
    '$stream_get'(char, stream(0), C), !,
    if_(list_member(" \n\t", C), Cs = [], '@word'(C, Cs)).
word([]).

find0(Q0, W, Is) :-
    term_arg0(Q0, 0, Dict),
    avlt_search(Dict, W, Is).
    % if_(avlt_member(Dict, W), avlt_search(Dict, W, Is), throw(unknown(W))).

'@handle'(Q, W, Is) :-
    find0(Q, W, Is), !.
'@handle'(_, W, [N]) :-
    catch(number_char(W, N), syntax_error(_), false), !.
'@handle'(_, W, _) :-
    throw(unknown(W)).

'@execute'(I, Q0, Q) :-
    throw(unimplemented);

% issue: execution token, where? what?
execute(I, Q0, Q) :-
    term_arg0(Q0, 1, Insn),
    find1(I, Insn, Is), !,
    list_foldl('@execute', Is, Q0, Q).
execute(I, Q0, Q) :-
    integer(I, Q0, Q).

forth(Q0, Q) :-
    W = [_|_],
    word(W), !,
    '@handle'(Q, W, Is),
    list_foldl(execute, Is, Q0, Q1),
    forth(Q1, Q).
forth(Q, Q).

test :-
    init(Q0),
    forth(Q0, Q),
    portray_clause(user_error, Q),
    false.
