% Source: https://old.reddit.com/r/prolog/comments/v0984d/help_with_constraint_logic_programming/

:- use_module(library(clpz)).

% N0/D0 > N1/D1.
anomalous_cancellation(N, N0/D0, N1/D1) :-
    N in 0..sup,
    indomain(N),
    M #= N - 1,
    % Numerator cannot be zero, many trivial solution to avoid.
    [N0, N1] ins 1..M,
    % Denumerator cannot be zero.
    [D0, D1] ins 1..M,
    Log is ceiling(log(N) / log(10)),
    [K, L] ins 0..Log,
    % Constrains the first part.
    A0 #>= 0,
    A0 #< 10^K,
    B0 #>= 0,
    B0 #< 10^L,
    Z in 0..9, % Common digit
    A #>= 0,
    B #>= 0,
    N0 #> N1,
    D0 #> D1,
    N0 #< D0,
    N1 #< D1,
    % Remove solution like 10/50=1/5.
    Z + max(A0, B0) #> 0,
    % The last part A, B are constrained with N0, D0.
    N0 #= A0 + Z * 10^K + A * 10^(K + 1),
    D0 #= B0 + Z * 10^L + B * 10^(L + 1),
    N1 #= A0 + A * 10^K,
    D1 #= B0 + B * 10^L,
    N0 * D1 #= N1 * D0,
    % TODO: The best way to label, which variables to label.
    Vs = [K, L, Z, A0, A, B0, B],
    % Vs = [K, L, Z, A0, A, B0, B, N0, D0, N1, D1],
    labeling([ff], Vs).
