:- include("test").

bad(E) :-
    krivine2(1024, E, _), !,
    false.
bad(_).

% \\\201
test_krivine :-
    % Nth = 4714, S = 6,
    % Nth = 4715, S = 6,
    % Nth = 43960, S = 7,
    % Nth = 81, S = 4,
    blc_nat(S),
    call_nth(blc_gen(S, E0), Nth),
    % catch(\+ krivine2(1024, E0, E1), _, false),
    catch(bad(E0), limit, (portray_clause(user_error, S-Nth), false)),
    portray_clause(user_error, S-Nth),
    % blc_type(E0, T),
    % Q0 = s(E0,[],[]),
    % Q = s(E1,[],_),
    % foldl('@kstep', Q0, Q),
    % list_foldl('@list_link'('@kstep'), Qs, Q0, Q),
    % \+ '@kstep'(Q, _),
    % \+ '@koutput'(Q, _),
    % a(_E0,_) = E0, blc_nor(_E0, _E1), _E0 = _E1,
    % \+ list_element([5-572,6-4675,6-4678,6-4695,6-4723,7-42703], S-Nth),
    % blc_cbn(E0, E2),
    % krivine0(E0, E1), dif(E1, E2),
    % \+ krivine(E0, _),
    % krivine(E0, E1), dif(E1, E2),
    % blc_cbn(E0, E2), dif(E1, E2),
    So = stream(1),
    number_chars(Nth, Ns0),
    number_chars(S, Ns1),
    phrase_to_stream(
        (   Ns0, ". ", Ns1,
            " ", print(E0), " = ", print(E1),% " = ", print(E2),
            ": ", '@portray_clause'(T)
        ),
        So
    ), '$stream_flush'(So),
    % phrase(print(E0), Cs0),
    % phrase(print(E), Cs),
    % list_map('$write_atomic'(So), [Nth,'. ',S,' ']),
    % list_map('$stream_put'(char, So), Cs0),
    % list_map('$stream_put'(char, So), " = "),
    % list_map('$stream_put'(char, So), Cs),
    % list_map('$stream_put'(char, So), ": "),
    % portray_clause(So, T),
    false.
