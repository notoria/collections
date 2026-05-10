:- library("dcg").
:- library("list").

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

fetch(I) --> state(s([I|Is],Vs), s(Is,Vs)).

execute([]) --> state(s(Is,Vs),s(Is,[[]|Vs])).
execute([W|Ws]) --> state(s(Is,Vs),s(Is,[[W|Ws]|Vs])).
execute(swap) --> state(s(Is,[A,B|Vs]),s(Is,[B,A|Vs])).
execute(dup) --> state(s(Is,[A|Vs]),s(Is,[A,A|Vs])).
execute(zap) --> state(s(Is,[_|Vs]),s(Is,Vs)).
execute(call) --> state(s(Is0,[Is1|Vs]),s(Is,Vs)),
    { list_append(Is1, Is0, Is) }.
execute(cons) --> state(s(Is,[A,B|Vs]),s(Is,[C|Vs])),
    { list_append([B], A, C) }.
execute(sons) --> state(s(Is,[A,B|Vs]),s(Is,[B,C|Vs])),
    { list_append([B], A, C) }.
execute(dip) --> state(s(Is0,[A,B|Vs]),s(Is,Vs)),
    { list_append(A, [B], C), list_append(C, Is0, Is) }.
% execute(k) --> state(s(Is0,[A,_|Vs]),s(Is,Vs)),
%     { list_append(A, Is0, Is) }.
% execute(cake) --> state(s(Is,[A,B|Vs]),s(Is,[C,[B|A]|Vs])),
%     { list_append(A, [B], C) }.

loop([_|Ls]) -->
    fetch(I), !,
    execute(I),
    loop(Ls).
loop(_) --> [].

interpreter(Is, Vs0, Vs) :-
    phrase(loop(_), [s(Is,Vs0)|_], [s([],Vs)]).

