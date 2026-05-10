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
    list_length(Cs0, _N0),
    % portray_clause(user_error, length(_N0)),
    list_length(Cs1, N1),
    call_nth(list_map(list_element(Cs0), Cs1), Nth),
    % Cs = Cs1,
    % list_append(_, ".", Cs1), Cs = Cs1,
    list_append(Cs1, "\n.", Cs),
    portray_clause(user_error, N1-Nth-Cs),
    catch(term_from_chars(_, [], Cs, _), error(syntax_error(_),_), false),
    % \+ list_append(_, ".", Cs),
    portray_clause(user_output, N1-Nth),
    false.

% =time -p ordines -t halt -l basic -g 'test(5)' 2> log_chars.pl 1> log_ordines.pl
