:- include("tools/bindings").

permutation(Es0, Es) :-
    list_equisized(Es0, Es),
    list_foldl(list_select, Es0, Es, []).

template(_=[_|_]).

result(G_0, R) :-
    catch((G_0, R = true), error(E,_), R = E), !.
    % (   variable(R) ->
    %     R = true
    % ;   true
    % ).
result(G_0, false).

test :-
    list_length(Gs0, N),
    list_map(template, Gs0),
    Gs = [_=[]|Gs0],
    term_variables(Gs, Vs0),
    call_nth(bindings(Vs0), P),
    log('$integer_ddqr'(floor, P, 65536, _, 0), [N,P]),
    term_variables(Vs0, Vs),
    list_append(_, [A0|As], Vs), list_append(_, [A|_], As),
    copy_term(s(Gs,A0,A), S),
    list_map(call, Gs),
    list_map(result, [dif(A0,A),'$dif'(A0,A)], Rs),
    list_chain(@\=, Rs),
    throw(S+Rs).

log(G_0, T) :-
    call(G_0),
    write_to_stream(user_error, [ops(true)], T),
    write_to_stream(user_error, [ops(true),quoted(false)], '\n'),
    flush_stream(user_error),
    false.
log(_, _).
