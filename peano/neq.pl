neq(0, s(_)).
neq(s(N), M) :-
    % Switch args, to use first-arg indexing
    '@neq'(M, s(N)).

'@neq'(0, s(_)).
'@neq'(s(N), s(M)) :-
    % Switch args back, to fix choicepoint
    neq(M, N).
