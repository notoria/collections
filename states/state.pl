'@state_call'(Key, T, G_0, G_3, _) :-
    call(G_0),
    '$istorage_list'(fifo, Key, [Q0], []),
    % '$istorage_index'(Key, 0, Q0),
    call(G_3, T, Q0, Q),
    % '$istorage_clear'(Key),
    '$istorage_insert'(Key, 0, Q),
    % '$istorage_insert'(shift, Key, 0, Q),
    % '$istorage_insert'(write, Key, 0, Q),
    false.
'@state_call'(Key, _, _, _, Q) :-
    '$istorage_list'(fifo, Key, [Q0], []),
    % '$istorage_index'(Key, 0, Q0),
    '$istorage_release'(Key),
    Q = Q0.

'@state_error'(Key, E) :-
    '$istorage_release'(Key),
    throw(E).

% '@state'(T, G_0, G_3, Q0, Q) :-
%     '$istorage_reserve'(Key),
%     '$istorage_insert'(Key, 0, Q0),
%     '@state_call'(Key, T, G_0, G_3, Q).

state(T, G_0, G_3, Q0, Q) :-
    catch('$istorage_reserve'(Key), E, '@state_error'(Key, E)),
    catch('$istorage_insert'(Key, 0, Q0), E, '@state_error'(Key, E)),
    catch('@state_call'(Key, T, G_0, G_3, Q), E, '@state_error'(Key, E)).


:- library("list").
:- library("format").

% list(E, Es, [E|Es]).
% ?- state(E, list_element("abc", E), list, [], "abc").
