:- include("tools/bindings").

% template(_=_).
% template(_='.'(_)).
template(_='.'(_,_)).
% template(_=','(_,_)).
% template(_='.'(_,_,_)).

log(G_0, T) :-
    call(G_0),
    write_to_stream(user_error, [ops(true)], T),
    write_to_stream(user_error, [ops(true),quoted(false)], '\n'),
    flush_stream(user_error),
    false.
log(_, _).

run :-
    % N = 4,
    between(1, 3, N),
    list_length(Ts0, N),
    writeq(N), nl, flush_stream(user_output),
    list_map(template, Ts0),
    % Ts = [_=[]|Ts0],
    Ts = Ts0,
    term_variables(Ts, Vs0),
    call_nth(bindings(Vs0), P),
    % P @> 21504,
    % P @> 27648,
    log('$integer_ddqr'(floor, P, 1024, _, 0), [N,P]),
    term_variables(Vs0, Vs),
    % Begin.
    % list_equisized(Ts, [G0|Gs0]),
    % list_foldl(list_select, [G0|Gs0], Ts, []),
    % list_foldl(conj, Gs0, G0, G),
    % list_element(Vs, V),
    % '$compile_predicates_from_clauses'([(term(V):-G)]),
    findall(
        (term(V):-G),
        (   list_equisized(Ts, [G0|Gs0]),
            list_foldl(list_select, [G0|Gs0], Ts, []),
            list_foldl(conj, Gs0, G0, G),
            list_element(Vs, V)
        ),
        Cs
    ),
    '$compile_predicates_from_clauses'(Cs),
    % call(term, T),
    % writeq((term(V):-G)), nl,
    call_nth(term(T), I),
    copy(T, U), test(I, T, U),
    (   succ(I0, I),
        list_nth0(I0, Cs, C),
        writeq(C), nl, '$flush_stream'(user_output)
    ),
    halt.

clauses :-
    between(1, 3, N),
    list_length(Ts, N),
    list_map(template, Ts),
    term_variables(Ts, Vs0),
    bindings(Vs0),
    term_variables(Vs0, Vs),
    list_equisized(Ts, [G0|Gs0]),
    list_foldl(list_select, [G0|Gs0], Ts, []),
    list_foldl(conj, Gs0, G0, G),
    list_element(Vs, V),
    writeq((term(V):-G)),
    list_map('$write_atomic'(user_output), ".\n"),
    false.

conj(G0, G, (G0,G)).

test(_, T, _) :-
    '$copy'(T, _),
    '$gc',
    false.
test(_, T, U) :-
    \+ '$term_variant'(T, U).
test(I, _, U) :-
    call_nth(term(T), I),
    \+ '$term_variant'(T, U).
