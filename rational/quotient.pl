:- library("is").

q_add(N0/D0, N1/D1, N/D) :-
    N2 is N0*D1+N1*D0,
    D2 is D0*D1,
    G is gcd(N2,D2),
    N is N2/G,
    D is D2/G.

q_neg(N0/D, N/D) :-
    N is -N0.

q_mul(N0/D0, N1/D1, N/D) :-
    N2 is N0*N1,
    D2 is D0*D1,
    G is gcd(N2,D2),
    N is N2/G,
    D is D2/G.

q_inv(N0/D0, N/D) :-
    D is abs(N0),
    N is sign(N0)*D0.


:- library("dcg").
:- library("list").

q_identity(E) --> [E].

q_map(_G__1, []) --> [].
q_map(G__1, [E|Es]) --> call(G__1, E), q_map(G__1, Es).

q_digits(N0/D0) -->
    { N is (abs(N0) mod D0)*2, D is D0*2 },
    q_integer(N0/D0), ".", q_fraction(N/D).

q_ndigits(N, Q0, Cs) :-
    integer(N),
    N @>= 0,
    phrase(q_ndigits(N, Q0), Cs0),
    once(list_append(Cs1, ['.'|Cs2], Cs0)),
    L is max(N, 1),
    list_length(Cs3, L),
    list_append(Cs2, Cs4, Cs3),
    list_append(Cs4, _, ['0'|Cs4]),
    list_append(Cs1, ['.'|Cs3], Cs).

q_ndigits(E, Q0) -->
    {   D is 10^E,
        q_mul(D/1, Q0, Q1),
        q_add(1/2, Q1, N0/D0),
        N is N0 div D0
    },
    q_digits(N/D).

'@q_integer_sgn'(>) --> "-".
'@q_integer_sgn'(=) --> [].
'@q_integer_sgn'(<) --> [].

% q_integer(N0/D) -->
%     { N0 @< 0 }, !,
%     "-",
%     { N is -N0 },
%     q_integer(N/D).
% q_integer(N/D) -->
%     { I is N div D, number_chars(I, Cs) },
%     q_map(q_identity, Cs).
q_integer(N/D) -->
    {   I is abs(N) div D,
        S is sign(N),
        term_compare(O, 0, S),
        number_chars(I, Cs)
    },
    '@q_integer_sgn'(O),
    q_map(q_identity, Cs).

q_fraction(0/1) -->
    !.
q_fraction(0/_) -->
    !, "0".
q_fraction(N0/D0) -->
    {   I is (10*N0) div D0,
        number_chars(I, [C]),
        N1 is 10*N0,
        N2 is -I*D0,
        q_add(N1/D0, N2/D0, N/D)
    },
    [C],
    q_fraction(N/D).

float_rational(F, Q) :-
    F = 0.0, !,
    Q = 0/1.
float_rational(F0, Q) :-
    '$float_sgn'(F0, S0),
    '$float_mul'(S0, F0, F),
    F @=< 9007199254740991.0, !,
    '$number_convert'(integer, S0, S),
    float_mul(F, N0, 0, E),
    N is S*N0,
    D is 2^E,
    q_mul(1/1, N/D, Q).
float_rational(F0, Q) :-
    '$float_sgn'(F0, S0),
    '$float_mul'(S0, F0, F),
    '$number_convert'(integer, S0, S),
    float_div(F, N0, 0, E),
    N is S*N0*2^E,
    D = 1,
    q_mul(1/1, N/D, Q).

float_mul(X0, X, N0, N) :-
    % X0 @>= 1.0,
    X0 @>= 4503599627370496.0,
    X0 @=< 9007199254740991.0,
    number_chars(X0, Cs0),
    list_append(Cs, ".0", Cs0), !,
    number_chars(X, Cs),
    N = N0.
    % '$number_convert'(integer, X0, X1),
    % '$number_convert'(  float, X1, X0),
    % !,
    % '$number_convert'(integer, X0, X),
    % N = N0.
float_mul(X0, X, N0, N) :-
    % X0 @< 4503599627370496.0,
    % X0 @< 9007199254740991.0,
    '$float_mul'(2.0, X0, X1),
    succ(N0, N1),
    float_mul(X1, X, N1, N).

float_div(X0, X, N0, N) :-
    % X0 @>= 1.0,
    X0 @>= 4503599627370496.0,
    X0 @=< 9007199254740991.0,
    number_chars(X0, Cs0),
    list_append(Cs, ".0", Cs0), !,
    number_chars(X, Cs),
    N = N0.
    % '$number_convert'(integer, X0, X1),
    % '$number_convert'(  float, X1, X0),
    % !,
    % '$number_convert'(integer, X0, X),
    % N = N0.
float_div(X0, X, N0, N) :-
    % X0 @> 9007199254740991.0,
    '$float_mul'(2.0, X1, X0),
    succ(N0, N1),
    float_div(X1, X, N1, N).

float_rational2(F, Q) :-
    number_chars(F, Cs),
    rational_chars(Q, Cs).

rational_chars(R, Cs) :-
    phrase((q_map(q_identity, Cs0), ("e";"E"), ("+";[]), q_map(q_identity, Es)), Cs), !,
    list_map(dif('e'), Cs0),
    list_map(dif('E'), Cs0),
    rational_chars(R0, Cs0),
    number_chars(E, Es),
    term_compare(O, 0, E),
    p10(O, E, R1),
    q_mul(R0, R1, R).
rational_chars(R, Cs) :-
    phrase((q_map(q_identity, Ds0), ".", q_map(q_identity, Ds1)), Cs), !,
    list_append(Ds0, Ds1, Ds2),
    number_chars(Num, Ds2),
    list_length(Ds1, E1),
    Den is 10^E1,
    q_mul(1/1, Num/Den, R).

p10(<, E, N/1) :-
    N is 10^E.
p10(=, 0, 1/1).
p10(>, E, 1/D) :-
    D is 10^ -E.


:- library("random").
:- library("fold").
:- library("format").
:- library("log").

test :-
    % false,
    integer_between(0, 10, E),
    U is 10^E-1,
    integer_between(0, U, M),
    log(user_error, 20, M, E-M),
    number_chars(M, Ds0),
    Dn is 2+E,
    list_length(Ds, Dn),
    list_append(['0','.'|_], Ds0, Ds),
    '$unique_variables'(Ds, Vs),
    list_map(=('0'), Vs),
    % portray_clause(user_error, E-Ds),
    number_chars(F, Ds),
    float_rational(F, Q0),
    float_rational2(F, Q1),
    integer_between(0, Dn, N),
    q_ndigits(N, Q0, Cs0),
    q_ndigits(N, Q1, Cs1),
    dif(Cs0, Cs1),
    number_chars(F0, Cs0),
    number_chars(F1, Cs1),
    dif(F0, F1),
    portray_clause(user_output, [E,F,N,Cs0,Cs1]),
    false.
test :-
    false,
    random_init(S0),
    call_nth(foldl(random_next, S0, S), Nth),
    Nth @>= 13185836,
    random_integer(S, I0),
    I is I0>>10,
    I @< 9007199254740991,
    '$number_convert'(  float, I, F0),
    '$float_mul'(F, 9007199254740991.0, F0),
    % portray_clause(user_error, F),
    float_rational(F, Q0),
    float_rational2(F, Q1),
    integer_between(0, 10, N),
    q_ndigits(N, Q0, Cs0),
    q_ndigits(N, Q1, Cs1),
    dif(Cs0, Cs1),
    number_chars(F2, Cs0),
    number_chars(F3, Cs1),
    dif(F2, F3),
    portray_clause(user_output, [Nth,F,N,Cs0,Cs1]),
    false.
