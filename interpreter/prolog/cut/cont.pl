% Wrong: mi((p(X),p(Y),!)).

mi(G) :-
    catch(catch(solve([G]), cut, false), err(E), throw(E)).

solve(Gs) :-
    writeq(Gs), nl,
    false.
solve([]).
solve([true|Gs]) :-
    !,
    solve(Gs).
solve([false|_]) :-
    !,
    false.
solve([(G0,G)|Gs]) :-
    !,
    solve([G0,G|Gs]).
% solve([(G0->G;_)|Gs]) :-
%     catch(solve([G0]), cut, false), !,
%     solve([G|Gs]).
% solve([(G;_)|Gs]) :-
%     \+ subsumes((_->_), G),
%     solve([G|Gs]).
% solve([(_;G)|Gs]) :-
%     !,
%     solve([G|Gs]).
solve([!|Gs]) :-
    solve(Gs).
solve([!|_]) :-
    throw(cut).
solve([catch(G, E, R)|Gs]) :-
    catch(solve([G|Gs]), err(E), solve([R|Gs])).
solve([throw(E)|_]) :-
    throw(err(E)).
% solve([once(G)|Gs]) :-
%     !,
%     catch(solve(G), cut, false), !,
%     solve(Gs).
solve([G0|Gs0]) :-
    % catch((head_body(G0, Gs, Gs0), solve(Gs)), cut, false).
    catch(step(G0, Gs0), cut, false).

step(G0, Gs0) :-
    head_body(G0, Gs, Gs0),
    % findall(G0-Gs, head_body(G0, Gs, Gs0), GGs), '$list_element'(Gss, G0-Gs),
    solve(Gs).

% head_body(true, Gs, Gs).
% head_body((G0,G), [G0,G|Gs], Gs).
% head_body((G;_), [G|Gs], Gs).
% head_body((_;G), [G|Gs], Gs).
head_body(E=E, Rs, Rs).
head_body(p(a), Rs, Rs).
head_body(p(b), Rs, Rs).
head_body(\+G, [G,!,false|Rs], Rs).
head_body(\+_, Rs, Rs).
head_body(=(A), [p(A),!,false|Rs], Rs).
head_body(=(1), Rs, Rs).
head_body(once(G), [G,!|Rs], Rs).
head_body(mi(G), [catch(catch(solve([G]), cut, false), err(E), throw(E))|Rs], Rs).
% head_body(solve(Gs0), Gs, Gs) :-
%     solve(Gs0).
head_body(solve([]), Rs, Rs).
head_body(solve([true|Gs]), [!,solve(Gs)|Rs], Rs).
head_body(solve([false|_]), [!,false|Rs], Rs).
head_body(solve([(G0,G)|Gs]), [!,solve([G0,G|Gs])|Rs], Rs).
head_body(solve([!|Gs]), [solve(Gs)|Rs], Rs).
head_body(solve([!|_]), [throw(cut)|Rs], Rs).
head_body(solve([catch(G, E, R)|Gs]), [catch(solve([G|Gs]), err(E), solve([R|Gs]))|Rs], Rs).
head_body(solve([throw(E)|_]), [throw(err(E))|Rs], Rs).
head_body(solve([G0|Gs0]), [catch((head_body(G0, Gs, Gs0), solve(Gs)), cut, false)|Rs], Rs).
head_body(head_body(H, Qs, Qs0), Rs, Rs) :-
    head_body(H, Qs, Qs0).
