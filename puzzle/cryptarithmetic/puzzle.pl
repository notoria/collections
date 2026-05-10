:- use_module(library(debug)).
:- use_module(library(clpz)).
:- use_module(library(lists)).
:- use_module(library(time)).


% Slow.
pow(B, D, S0-E0, S-E) :-
    #D #>= 0,
    #D #< #B,
    #S #= #S0- #D* #B^E0,
    #E #= #E0-1.

% Slow.
pow_(B, D, S0-E0, S-E) :-
    #D #>= 0,
    #D #< #B,
    #S #= #S0+ #D* #B^E0,
    #E #= 1+ #E0.

base_(B, D, S0, S) :-
    #D #>= 0,
    #D #< #B,
    #S #= #D+ #B* #S0.

puzzle(M, N) :-
    all_distinct([A,B,C,D,E,F,G,H]),
    foldl(base_(10), [A,B,C,D,F], 0, M), #A #\= 0,
    foldl(base_(10), [F,G,A], 0, N), #F #\= 0,

    foldl(base_(10), [D0,_,H,_,_,_], 0, T0), #D0 #\= 0,
    #T0 #= #M* #A,
    foldl(base_(10), [B,B,_,_,_], 0, T1), #B #\= 0,
    #T1 #= #M* #G,
    foldl(base_(10), [D2,_,H,_,_,_], 0, T2), #D2 #\= 0,
    #T2 #= #M* #F,

    foldl(base_(10), [D3,F,_,_,_,D,_,_], 0, T3), #D3 #\= 0,
    #T3 #= #M* #N.

    % * #T3 #= #T0+ #T1*10+ #T2*100. % Redundant constraints.
