call_semidet(G_0) :-
    findall(G_0, (call_nth(G_0, Nth), (Nth @> 1 -> ! ; true)), [G|Gs]),
    % (   Gs = [] ->
    %     G_0 = G
    % ;   throw(error(mode_error(semidet,G_0),call_semidet/1))
    % ).
    '@call_semidet'(Gs, G, G_0).

'@call_semidet'([], G, G).
'@call_semidet'([_|_], _, G_0) :-
    throw(error(mode_error(semidet,G_0),call_semidet/1)).
