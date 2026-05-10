:- library("list").

nat(0).
nat(s(N)) :-
    nat(N).

add(0, N, N).
add(s(N0), N1, s(N)) :-
    add(N0, N1, N).

sub(N0, N1, N) :-
    add(N0, N, N1).

% Source: https://stackoverflow.com/questions/6471978/prolog-infinite-rule/6472714
ackermann(0, N, s(N)). % rule 1
ackermann(s(M), 0, Result):-
   ackermann(M, s(0), Result). % rule 2
ackermann(s(M), s(N), Result):-
   ackermann(M, Result1, Result),
   ackermann(s(M), N, Result1). % rule 3d

ack(0, N, s(N)).
ack(s(M), N, S) :-
    '@ack'(N, s(M), S).

'@ack'(0, s(M), S) :-
    ack(M, s(0), S).
'@ack'(s(N), s(M), S) :-
    % list_foldl(call, [ack(s(M)),ack(M)], N, S).
    ack(s(M), N, S0),
    ack(M, S0, S).
