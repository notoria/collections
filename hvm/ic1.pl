:- library("dcg").
:- library("list").

state(S), [S] --> [S].
state(S0, S), [S] --> [S0,S].

rule(s(A), B+C) --> [A=B+D,C=s(D)].
rule(0, A+A) --> [].

rule(s(A), B*C) --> [A=D*E,E=F+C,B=dup(F,D)].
rule(0, A*B) --> [A=eps,B=0].

rule(s(A), dup(B,C)) --> [A=dup(D,E),B=s(D),C=s(E)].
rule(0, dup(A,B)) --> [A=0,B=0].

rule(s(A), eps) --> [A=eps].
rule(0, eps) --> [].

rule(con(A,B), dup(C,D)) --> [A=dup(E,F),B=dup(G,H),C=con(G,E),D=con(H,F)].
rule(con(A,B), eps) --> [A=eps,B=eps].

% rule(con(A,B), con(B,A)) --> []. % Yves Lafont (1997)
rule(con(A,B), con(A,B)) --> []. % Damiano Mazza (2006)
rule(dup(A,B), eps) --> [A=eps,B=eps].
rule(dup(A,B), dup(A,B)) --> [].
rule(eps, eps) --> [].

reduce -->
    state(S0, S),
    % {   list_foldl(list_select, [V=M,W=N], S0, S1), V == W,
    %     phrase(rule(M, N), S, S1)
    % }, !,
    {   % list_append(Q1, [V=M0|Q0], S0), list_append(Q2, [W=N0|Q3], Q0),
        % V == W,
        % list_append([Q1,Q2,Q3], S1),
        list_split(S0, S1, [V=M0,W=N0]), V == W,
        list_element([M0-N0,N0-M0], M-N),
        phrase(rule(M, N), S, S1)
    }, !,
    reduce.
reduce --> [].

test :-
    N0 = [_0=0,_1=s(_0),_2=s(_1),_2=dup(_3,_4),_3=_4*_5],
    writeq(N0), nl,
    Ns = [N0|_],
    % list_length(Ns, Nn),
    % writeq(Nn), nl,
    '$flush_stream'(user_output),
    % phrase(reduce, Ns, [_]),
    phrase(reduce, [N0|_], [N]),
    writeq(N), nl,
    % '$flush_stream'(user_output),
    false.
