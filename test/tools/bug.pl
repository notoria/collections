:- include("bindings").

test :-
    % list_length(Es0, 4),
    Es0 = [A,B,C,D],
    bagof(Vs-[A,B,C,D], (bindings([A,B,C,D]), term_variables(Es0, Vs)), Ess0),
    '$terms_sorted'(@=<, Ess0, Ess1),
    writeq(Ess1), nl,
    list_map('$term_arg0'(get, 1), Ess1, Ess),
    list_element(Ess, Es),
    writeq(Es), nl, flush_stream(user_output),
    false.
