:- library("dcg").
:- library("list").
:- library("fold").
:- library("format").

% ck([], Es, [[]|Es]).
% ck([F|Fs], Es, [[F|Fs]|Es]).
% ck(cake, [As,Bs|Es], [[Bs|As],Cs|Es]) :-
%     % list_append(Bs, _, _),
%     list_append(As, [Bs], Cs).
% ck(k, [As,Bs|Es0], Es) :-
%     % list_append(Bs, _, _),
%     list_append(As, Es0, Es).

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

fetch(I) --> state(s([I|Is],Vs), s(Is,Vs)).

execute([]) --> state(s(Is,Vs),s(Is,[[]|Vs])).
execute([W|Ws]) --> state(s(Is,Vs),s(Is,[[W|Ws]|Vs])).
execute(k) --> state(s(Is0,[A,_|Vs]),s(Is,Vs)),
    { list_append(A, Is0, Is) }.
execute(cake) --> state(s(Is,[A,B|Vs]),s(Is,[C,[B|A]|Vs])),
    { list_append(A, [B], C) }.

loop([_|Ls]) -->
    fetch(I), !,
    execute(I),
    loop(Ls).
loop(_) --> [].

interpreter(Is, Vs0, Vs) :-
    phrase(loop(_), [s(Is,Vs0)|_], [s([],Vs)]).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% fast(Is, Es, _) :-
%     portray_clause(user_error, Is-Es),
%     false.
fast([], Es, Es).
fast([I0|Is0], Es0, Es) :-
    step(I0, Is0, Es0, Is, Es1),
    fast(Is, Es1, Es).

step([], Is, Es, Is, [[]|Es]).
step([F|Fs], Is, Es, Is, [[F|Fs]|Es]).
step(cake, Is, [As,Bs|Es], Is, [Cs,[Bs|As]|Es]) :-
    % list_append(Bs, _, _),
    list_append(As, [Bs], Cs).
step(k, Is0, [As,Bs|Es], Is, Es) :-
    % list_append(Bs, _, _),
    list_append(As, Is0, Is).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

pgrm(D, T) :-
    nat(D),
    phrase('@pgrm1'(T, D, 0), Es),
    list_map(list_element([[],cake,k]), Es).

'@pgrm0'(E, D, D) --> [E].
'@pgrm0'([E|Es], D0, D) -->
    { D0 @> 0, '$integer_add'(D1, 1, D0) },
    '@pgrm0'(E, D1, D2),
    '@pgrm1'(Es, D2, D).

'@pgrm1'([], D, D) --> [].
'@pgrm1'([E|Es], D0, D) -->
    { D0 @> 0, '$integer_add'(D1, 1, D0) },
    '@pgrm0'(E, D1, D2),
    '@pgrm1'(Es, D2, D).

nat(N) :-
    variable(N), !,
    foldl('$integer_add'(1), 0, N).
nat(N) :-
    integer(N),
    N @>= 0.

foldl(G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

loop :-
    % Is = [[],[k],[cake,cake,cake,k],cake,cake,k].
    Dup = [[],cake,cake,k,cake,k],
    I = [[[]],cake,k,k],
    list_append(Dup, I, Is0),
    list_append([Is0], Is0, Is),
    portray_clause(user_output, Is),
    list_equisized(Ls, _),
    phrase(loop(Ls), [s(Is,[])], [S]),
    portray_clause(user_output, S).

program(Iss, Iss).
program(Iss0, Iss) :-
    findall(
        Is,
        (   gen(Iss0, Is),
            catch(interpreter(Is, [], _), error(resource_error(_),_), true)
        ),
        Iss1
    ),
    list_append(Iss0, Iss1, Iss2),
    '$sort'(@<, Iss2, Iss3),
    program(Iss3, Iss).

gen(Iss0, Is) :-
    list_map(list_element(Iss0), [Is0,Is1]),
    list_append(Is0, Is1, Is).
gen(Iss0, [Is]) :-
    list_element(Iss0, Is).

search0 :-
    program([[[]],[cake],[k]], Iss),
    list_length(Iss, N),
    portray_clause(user_output, N),
    % portray_clause(user_output, Iss),
    list_element(Iss, Is),
    catch(
        interpreter(Is, [], _),
        error(resource_error(_),_),
        portray_clause(user_output, Is)
    ),
    false.

:- library("log").

search :-
    nat(D),
    D @>= 15, % No loop below.
    call_nth(pgrm(D, Is), Nth),
    % D-Nth @> 15-301989888,
    log(user_error, 20, Nth, D-Nth),
    fast(Is, [], _),
    false.
