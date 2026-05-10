:- library("list").

% [A,B,C], all_different([A,B,C])
% [D,E,F], all_different([D,E,F])
% [G,H,I], all_different([G,H,I])

'@bindings'([], _Ws).
'@bindings'([V|Vs], Ws0) :-
    list_select(V, Ws0, Ws),
    '@bindings'(Vs, Ws).
'@bindings'([_|Vs], Ws) :-
    '@bindings'(Vs, Ws).

bindings([]).
bindings([Vs|Vss]) :-
    '$unique_variables'(Vss, Ws),
    '@bindings'(Vs, Ws),
    bindings(Vss).

%?- list_map(list_equisized(Vss), Vss), bindings(Vss).
%   Vss=[]
%;
%   Vss=[[_A]]
%;
%   Vss=[[_A,_B],[_C,_D]]
%;
%   Vss=[[_A,_B],[_B,_C]]
%;
%   Vss=[[_A,_B],[_C,_B]]
%;
%   Vss=[[_A,_B],[_A,_C]]
%;
%   Vss=[[_A,_B],[_A,_B]]
%;
%   Vss=[[_A,_B],[_C,_A]]
%;
%   Vss=[[_A,_B],[_B,_A]]
%;
%   Vss=[[_A,_B,_C],[_D,_E,_F],[_G,_H,_I]]

%?- list_map(list_equisized(Vss), Vss), list_length(Vss, N), countall(bindings(Vss), C).
%   Vss=[], N=0, C=1
%;
%   Vss=[[_A]], N=1, C=1
%;
%   Vss=[[_A,_B],[_C,_D]], N=2, C=7
%;
%   Vss=[[_A,_B,_C],[_D,_E,_F],[_G,_H,_I]], N=3, C=7786
%;
%   Vss=[[_A,_B,_C,_D],[_E,_F,_G,_H],[_I,_J,_K,_L],[_M,_N,_O,_P]], N=4, C=12765175137

%?- M = 3, list_length(Vs0, M), list_map(list_equisized(Vs0), Vss), list_length(Vss, N), countall(bindings(Vss), C)
