succ(S, s(S)).

even(0).
even(s(s(S))) :-
    even(S).

odd(s(S)) :-
    even(S).

% even(0).
% even(s(S)) :-
%     odd(S).
% 
% odd(s(S)) :-
%     even(S).

next(N, N).
next(N0, N) :-
    succ(N0, N1),
    next(N1, N).

benchmark :-
    So = user_output,
    call_nth(next(0, S), 10485),
    repeat,
    even(S),
    '$write_atomic'(So, '.'),
    '$flush_stream'(So).

% =time -p /tmp/ordines -t halt even.pl -g benchmark | pv | cat > /dev/null
