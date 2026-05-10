:- library("fold").
:- library("list").

mi0(G, Gss) :-
    Bs0 = G,
    foldl(solve0, [s([G],Bs0)], [s([],Bs0)|Gss]).

solve0([s(Gs0,Bs0)|Gss0], Gss) :-
    step(Gs0, Bs0, Gss0, Gss).

step([], Bs0, Gss, Gss).
step([G0|Gs0], Bs0, Gss0, Gss) :-
    findall(s(Gs,Bs0), head_body(G0, Gs, Gs0), Gss, Gss0).

% head_body(G, _, _) :-
%     '$variable'(G), !,
%     throw(error(instantiation_error,solve/3)).
% head_body(false, _, _) :-
%     !, false.
head_body(true, Gs, Gs).
head_body((G0,G1), [G0,G1|Gs], Gs).
head_body(p(a), Gs, Gs).
head_body(p(b), Gs, Gs).
head_body(loop, [loop|Gs], Gs).


mi1(G, Gss) :-
    Bs0 = G,
    list_foldl(solve1, Hs0, s([s([G],Bs0)],Hs0), s([s([],Bs0)|Gss],_)).

solve1(_, s([s(Gs0,Bs0)|Gss0],[_|Hs]), s(Gss,Hs)) :-
    step(Gs0, Bs0, Gss0, Gss),
    next(Gss, Hs).

next([], []).
next([s(Gs,_)|Gss], Hs) :-
    next0(Gs, Gss, Hs).

next0([], Gss, Hs) :-
    next1(Gss, Hs).
next0([_|_], _, [_|_]).

next1([], []).
next1([_|_], _).
