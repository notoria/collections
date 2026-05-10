

%%%
%%% Set up the operators.
%%%
:- op(0, xfx, (=>)).
:- op(200, xfx, (=>)).


%%%
%%% The transition rules.
%%%
([{Env, Exp}|_], v(0), Stack) => (Env, Exp, Stack).
([_|Rest], v(N), Stack) => (Rest, v(M), Stack) :- M is N-1.
(Env, a(Operator, Operand), Stack) => (Env, Operator, [{Env, Operand}|Stack]).
(Env, l(Exp), [Top|Tail]) => ([Top|Env], Exp, Tail).

%%%
%%% initial_state(+C, ?S)
%%%
%%% Succeeds if S is the state that corresponds to the configuration
%%% which will execute C with an empty environment.
%%%
initial_state(Code, ([], Code, [])).

%%%
%%% final_state(+S, ?R)
%%%
%%% Succeeds if the state S is a final state with result R.
%%%
final_state(([], T, []), T).


%%%
%%% '@krivine'(+S, ?R)
%%%
%%% Succeeds if Krivine's machine transitions from S to a final
%%% state with result R. This is the transitive closure of the
%%% transition relation.
%%%
'@krivine'(State0, Result) :-
	State0 => State1,
	!,
	'@krivine'(State1, Result).
'@krivine'(State, Result) :-
	final_state(State, Result).

krivine(E0, E) :-
    initial_state(E0, S0),
    '@krivine'(S0, E).

%%%
%%% test.
%%%
%%% Should give Λ#0 as the result.
%%%
test :-
	initial_state(a(l(a(v(0), v(0))),l(v(0))), Start),
	'@krivine'(Start, Finish),
    portray_clause(user_output, Finish),
    false.
