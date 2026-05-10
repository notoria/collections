:- library("is").
:- library("list").
:- library("format").

solve :-
    Es0 = "0123456789",
    list_equisized(Es0, Es),
    call_nth(list_foldl(list_select, Es, Es0, []), 1000000),
    S = Es,
    portray_clause(user_output, S).
