:- library("list").
:- library("format").
:- op( 200,  fy, +).
:- op(1105, xfy, '|').

% charset("\n!""%'()*+,-./01;Z[\\]_`n{|}").
charset("\n!""%'()*+,-./01;Z[\\]n{|}").

test :-
    test(_).

test(N1) :-
    charset(Cs0),
    list_length(Cs0, N0),
    portray_clause(user_error, length(N0)),
    list_length(Cs1, N1),
    call_nth(list_map(list_element(Cs0), Cs1), Nth),
    list_append(Cs1, "\n.", Cs),
    portray_clause(user_error, N1-Nth-Cs),
    catch(term_from_chars(T, [], Cs, _), error(syntax_error(_),_), false),
    '@test@0'(N1-Nth, T, Ds),
    '@test@1'(N1-Nth, Ds, U),
    \+ variant(T, U),
    portray_clause(user_output, N1-Nth),
    false.

'@test@0'(_, T, Ds) :-
    Os = [squote(true),dquote(true),ops(true)],
    term_to_chars(T, Os, Ds, "\n."), !.
'@test@0'(N1-Nth, _, _) :-
    portray_clause(user_output, N1*Nth),
    false.

'@test@1'(_, Ds, U) :-
    catch(term_from_chars(U, [], Ds, _), error(syntax_error(_),_), true), !.
'@test@1'(N1-Nth, _, _) :-
    portray_clause(user_output, N1+Nth),
    false.
