:- include("lexer").
:- include("parser").


test :-
    '$args'(As),
    append(_, ["--",Cs|_], As),
    writeq(Cs), nl,
    tokens(Cs, Ts),
    writeq(Ts), nl,
    % parser(Ts, Fs),
    phrase(statement(none, Fs), Ts),
    writeq(Fs), nl,
    false.
