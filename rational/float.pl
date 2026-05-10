:- use_module(library(between)).
:- use_module(library(debug)).
:- use_module(library(random)).
:- use_module(library(format)).
:- use_module(library(iso_ext)).
:- use_module(library(freeze)).
:- use_module(library(dif)).
:- use_module(library(reif)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).


float(Ds0, Ds1, S, Ds2, Cs) :-
    [D0|_] = Ds0,
    dif(D0, '0'),
    Ds1 = [_|_],
    [D2|Ds3] = Ds2,
    freeze(Ds3, if_(Ds3=[], true, dif(D2, '0'))),
    phrase(float(Ds0, Ds1, S, Ds2), Cs).

float(Ds0, Ds1, S, Ds2) -->
    digits(Ds0), ".", digits(Ds1), "e", sign(S), digits(Ds2).

digits([]) --> [].
digits([C|Cs]) -->
    [C], { member(C, "0123456789") },
    digits(Cs).

sign(+) --> "+".
sign(-) --> "-".

float_with_n_decimal_digits(F, N) -->
   {  Fr is abs(float_fractional_part(F)),
      FrR0 is round(Fr*10^N),
      I0 is truncate(F),
      (  FrR0 >= 10^N
      -> I is I0+truncate(sign(F)), FrR = FrR0
      ;  I = I0, FrR is FrR0+10^N
      )
   },
   ( { I=0, F<0, FrR>10^N } -> "-0" ; { number_chars(I, Is) }, seq(Is) ),
   ".",
   ( { FrR = 1 } -> "0" ; { number_chars(FrR, ['1'|FrRs]) }, seq(FrRs) ).

float_with_n_decimal_digits0(F, N, Cs) :-
    number_chars(F, _),
    succ(N, _),
    R is F rdiv 1,
    I0 is round(R*10^N),
    S is sign(I0),
    I is abs(I0),
    number_chars(I, Ds0),
    length(Ds0, Dn0),
    (   Dn0 =< N
    ->  Dn is N+1,
        length(Ds, Dn),
        append(Ds1, Ds0, Ds),
        append(Ds1, _, ['0'|Ds1])
    ;   Ds = Ds0
    ),
    (   N =:= 0
    ->  append(Ds, "0", Es),
        L = 1
    ;   Es = Ds,
        L = N
    ),
    length(Es1, L),
    append(Es0, Es1, Es),
    append(Es0, ['.'|Es1], Cs0),
    (   S < 0
    ->  Cs = [-|Cs0]
    ;   Cs = Cs0
    ).
% float_with_n_decimal_digits0(F, N, Cs) :-
%     number_chars(F, _),
%     succ(N, _),
%     float_rational(F, R0),
%     R is round(R0*10^N) rdiv 10^N,
%     phrase(rational_decimal_digits(R), Cs0),
%     append(Cs1, ['.'|Cs2], Cs0),
%     L is max(N, 1),
%     length(Cs3, L),
%     append(Cs2, Cs4, Cs3),
%     append(Cs4, _, ['0'|Cs4]),
%     append(Cs1, ['.'|Cs3], Cs).

float_decimal_digits(F, Cs) :-
    number_chars(F, _),
    float_rational(F, R),
    phrase(rational_decimal_digits(R), Cs).

rational_decimal_digits(R0) -->
    { R0 < 0 }, !,
    "-",
    { R is abs(R0) },
    rational_decimal_digits(R).
rational_decimal_digits(R0) -->
    {   R0 >= 0,
        I is truncate(R0),
        number_chars(I, Cs),
        R is R0-I
    },
    seq(Cs),
    ".",
    fraction(0, R).

fraction(0, R) -->
    { R =:= 0 }, !, "0".
fraction(1, R) -->
    { R =:= 0 }, !.
fraction(_, R0) -->
    {   R1 is R0*10,
        I is truncate(R1),
        number_chars(I, [C]),
        R is R1-I
    },
    [C],
    fraction(1, R).

float_rational(X, R) :-
    X =:= 0, !,
    R is 0 rdiv 1.
float_rational(X0, R) :-
    abs(X0) =< 2^53-1, !,
    S is truncate(sign(X0)),
    X1 is abs(X0),
    float_mul(X1, X, 0, N),
    R is S*X rdiv 2^N.
float_rational(X0, R) :-
    S is truncate(sign(X0)),
    X1 is abs(X0),
    float_div(X1, X, 0, N),
    R is S*X*2^N rdiv 1.

float_mul(X0, X, N0, N) :-
    % X0 @>= 1.0,
    X0 @>= 4503599627370496.0,
    X0 @=< 9007199254740991.0,
    number_chars(X0, Cs0),
    append(Cs, ".0", Cs0), !,
    number_chars(X, Cs),
    N = N0.
float_mul(X0, X, N0, N) :-
    % X0 @< 4503599627370496.0,
    % X0 @< 9007199254740991.0,
    X1 is X0*2.0,
    succ(N0, N1),
    float_mul(X1, X, N1, N).

float_div(X0, X, N0, N) :-
    % X0 @>= 1.0,
    X0 @>= 4503599627370496.0,
    X0 @=< 9007199254740991.0,
    number_chars(X0, Cs0),
    append(Cs, ".0", Cs0), !,
    number_chars(X, Cs),
    N = N0.
float_div(X0, X, N0, N) :-
    % X0 @> 9007199254740991.0,
    X1 is X0/2.0,
    succ(N0, N1),
    float_div(X1, X, N1, N).


float_with_n_decimal_digits1(F, N, Cs) :-
    number_chars(F, As0),
    if_(memberd_t(e, As0), from_e_notation(As0, As1), As1 = As0),
    once(phrase((seq(Ds0), ".", seq(Ds1)), As1)),
    append(Ds0, Ds1, Ds2),
    number_chars(Num, Ds2),
    length(Ds1, N1),
    Den is 10^N1,
    R0 is Num rdiv Den,
    R is round(R0*10^N) rdiv 10^N,
    phrase(rational_decimal_digits(R), Cs0),
    append(Cs1, ['.'|Cs2], Cs0),
    L is max(N, 1),
    length(Cs3, L),
    append(Cs2, Cs4, Cs3),
    append(Cs4, _, ['0'|Cs4]),
    append(Cs1, ['.'|Cs3], Cs).

% last_digits(<, N0, N, _, _, Cs0, Cs) :-
%     N1 is N-N0,
%     length(Ds, N1),
%     append(Ds, _, ['0'|Ds]),
%     append(Cs0, Ds, Cs).
% last_digits(=, _, _, _, _, Cs, Cs).
% last_digits(>, _, N, Ds0, Ds1, _, Cs) :-
%     length(Ds2, N),
%     append(Ds2, _, Ds1),
%     zero(Ds2, Ds),
%     append(Ds0, ['.'|Ds], Cs).

zero([], "0").
zero([C|Cs], [C|Cs]).

rational_chars(R, Cs) :-
    phrase((seq(Cs0), ("e";"E"), ("+";[]), seq(Es)), Cs), !,
    maplist(dif('e'), Cs0),
    maplist(dif('E'), Cs0),
    rational_chars(R0, Cs0),
    number_chars(E, Es),
    compare(O, 0, E),
    p10(O, E, R1),
    R is R0*R1.
rational_chars(R, Cs) :-
    phrase((seq(Ds0), ".", seq(Ds1)), Cs), !,
    append(Ds0, Ds1, Ds2),
    number_chars(Num, Ds2),
    length(Ds1, E1),
    Den is 10^E1,
    R is Num rdiv Den.

p10(<, E, R) :-
    R is 10^E rdiv 1.
p10(=, 0, R) :-
    R is 1 rdiv 1.
p10(>, E, R) :-
    R is 1 rdiv 10^ -E.

from_e_notation(Cs0, _) :-
    \+ ground(Cs0), !,
    throw(error(instantiation_error,from_e_notation/2)).
from_e_notation(Cs0, Cs) :-
    [E0|_] = Es, dif(E0, '+'),
    phrase((seq(Ds0), ".", seq(Ds1), ("e";"E"), ("+";[]), seq(Es)), Cs0),
    maplist(dif('.'), Ds0),
    maplist(dif('.'), Ds1),
    !,
    number_chars(_, Ds1),
    number_chars(E, Es),
    [D0|_] = Ds0,
    if_(D0 = (-), [_|Ds2] = Ds0, Ds2 = Ds0),
    number_chars(_, Ds2),
    reverse(Ds2, Rs0),
    digits(E, Rs0, Ds1, Cs1),
    if_(D0 = (-), Cs = [D0|Cs1], Cs = Cs1).

digits(E, Ds0, Ds1, Cs) :-
    compare(R, 0, E),
    '@digits'(R, E, Ds0, Ds1, Cs).


digit('0', [], []).
digit(C, [C|Cs], Cs).

'@digits'(<, E0, Ds0, Ds1, Cs) :-
    E is E0-1,
    digit(D, Ds1, Ds),
    digits(E, [D|Ds0], Ds, Cs).
'@digits'(=, _, Ds0, Ds1, Cs) :-
    digit(D0, Ds0, Ds2),
    reverse([D0|Ds2], Rs0),
    digit(D1, Ds1, Ds3),
    Rs1 = [D1|Ds3],
    append(Rs0, ['.'|Rs1], Cs).
'@digits'(>, E0, Ds0, Ds1, Cs) :-
    E is E0+1,
    digit(D, Ds0, Ds),
    digits(E, Ds, [D|Ds1], Cs).

test :-
    R0 = 1.9999999999999998,
    % Full fraction, maximum exponent (2046, normal)
    R1 = 1.7976931348623157e+308,
    float_rational(R0, Q0),
    float_rational(R1, Q1),
    Q0 =\= Q1 rdiv 2^(2046-1023),
    throw(error(1)).
test :-
    R0 = 1.9999999999999998,
    % Full fraction, minimum exponent (1, normal)
    R1 = 4.4501477170144023e-308,
    float_rational(R0, Q0),
    float_rational(R1, Q1),
    % Q0 =\= Q1 rdiv 2^(1-1023),
    Q0 =\= Q1 * 2^(1023-1),
    throw(error(2)).

search :-
    repeat,
    random(F),
    between(0, 14, N),
    float_with_n_decimal_digits0(F, N, Cs0),
    phrase(float_with_n_decimal_digits(F, N), Cs1),
    number_chars(F0, Cs0),
    number_chars(F1, Cs1),
    F0 =\= F1,
    portray_clause(user_output, [F,N,F0-Cs0,F1-Cs1]),
    false.
search :-
    repeat,
    random(F),
    between(0, 14, N),
    float_with_n_decimal_digits0(F, N, Cs0),
    float_with_n_decimal_digits1(F, N, Cs1),
    number_chars(F0, Cs0),
    number_chars(F1, Cs1),
    F0 =\= F1,
    portray_clause(user_output, [F,N,F0-Cs0,F1-Cs1]),
    false.
