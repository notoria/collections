mi(G) :-
    catch(catch(solve(G), cut, false), err(E), throw(E)).

solve(true) :-
    !.
solve(false) :-
    !,
    false.
solve(!).
solve(!) :-
    throw(cut).
solve((G0,G)) :-
    !,
    solve(G0),
    solve(G).
solve((G0->G;_)) :-
    catch(solve(G0), cut, false), !,
    solve(G).
solve((G;_)) :-
    \+ subsumes((_->_), G),
    solve(G).
solve((_;G)) :-
    !,
    solve(G).
solve((G0->G)) :-
    catch(solve(G0), cut, false), !,
    solve(G).
solve(catch(G, E, R)) :-
    !,
    catch(solve(G), err(E), solve(R)).
solve(throw(E)) :-
    !,
    throw(err(E)).
solve(call(G)) :-
    !,
    catch(solve(G), cut, false).
solve(G0) :-
    % catch((head_body(G0, G), solve(G)), cut, false).
    catch(step(G0), cut, false).

step(G0) :-
    % head_body(G0, G),
    findall(G0-G, head_body(G0, G), Gs), '$list_element'(Gs, G0-G),
    solve(G).

head_body(E=E, true).
head_body(p(a), true).
head_body(p(b), true).
head_body(repeat, true).
head_body(repeat, repeat).
head_body(test(X,Y,Z), \+ (X,Y,Z)).
head_body(\+G, (call(G),!,false)).
head_body(\+_, true).
head_body(mi(G), catch(catch(solve(G), cut, false), err(E), throw(E))).
head_body(solve(true), !).
head_body(solve(false), (!, false)).
head_body(solve((G0,G)), (!, solve(G0), solve(G))).
% solve((G0->G)) :-
%     catch(solve(G0), cut, false), !,
%     solve(G).
% solve((G0->G;_)) :-
%     catch(solve(G0), cut, false), !,
%     solve(G).
% solve((G;_)) :-
%     \+ subsumes((_->_), G),
%     solve(G).
% solve((_;G)) :-
%     !,
%     solve(G).
head_body(solve(!), true).
head_body(solve(!), throw(cut)).
head_body(solve(catch(G, E, R)), (!, catch(solve(G), err(E), solve(R)))).
head_body(solve(throw(E)), (!, throw(err(E)))).
head_body(solve(G0), catch((head_body(G0, G), solve(G)), cut, false)).
head_body(head_body(G0, G), true) :-
    head_body(G0, G).


level(N, G0, G) :-
    N @= 0, !,
    G = G0.
level(N, G0, mi(G)) :-
    succ(N0, N),
    level(N0, G0, G).
