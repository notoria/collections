:- library("dcg").
:- library("reif").

line(Cs0, [C|Cs1], Cs) :-
    '@line'(Cs0, [C|Cs1], Cs).

'@line'(Cs0, [], []) :-
    Cs0 = [].
'@line'(Cs0, [C|Cs1], Cs) :-
    if_(C='\n', '@line0'(Cs0, [C|Cs1], Cs), '@line1'(Cs0, [C|Cs1], Cs)).

'@line0'([], [_|Cs], Cs).

'@line1'([C|Cs0], [C|Cs1], Cs) :-
    '@line'(Cs0, Cs1, Cs).
