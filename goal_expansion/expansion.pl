:- use_module(library(between), [between/3]).
:- use_module(library(lists), [append/3,member/2]).
:- use_module(library(iso_ext), [call_nth/2,subsumes_term/2,succ/2]).

% A Prolog engine is like a Linux distribution in how it handles library.

% After term_expansion/2, term-to-body conversion must happen.

% Before goal_expansion/2, term-to-body conversion must happen (otherwise how to handle variable in goal position?).

% Before execution, term-to-body conversion must happen.

% goal_expansion/2 cannot be done on data.

% If no goal_expansion/2 at run-time then assert(a|z)/2 doesn't matter.
% If no goal_expansion/2 at run-time then at compile-time no walking of call/N,N>0.

% solve(G0) :- \+ constr(G0), expand_goal(G0, G1), clause(G1, G), solve(G).
% solve(true).
% solve((G0,G)) :- solve(G0), solve(G).

% Constructs cannot be expanded otherwise does it make sense to walk a goal.
% Does goal_expansion/2 have to make progress? Why would the user try to expand something that doesn't expand?

% Is one allowed to goal expand (',')/2?
% If yes then the user must provide everything, which is not true? How can the user expand (',')/2? Does the user know all the constructs?
% If no then expand_goal/2 must walk the goal.

% solve(G0) :- expand_goal(G0, G), solve_(G).
% solve_(G0) :- \+ constr(G0), clause(G0, G), solve(G).
% solve_(true).
% solve_((G0,G)) :- solve(G0), solve(G).

% goal_expansion/2 must succeed once (otherwise which code to compile, to execute?).

% goal_expansion(H, G) is analogous to to having (H :- G).

expand_goal(G0, G) :-
    var(G0), !,
    throw(error(instantiation_error,expand_goal/2)).
% expand_goal(G0, G) :-
%     % If call/N,N>0 is allowed.
%     var(G0), !,
%     G = G0.
% expand_goal(G0, G) :-
%     constr(G0),
%     goal_expander(G0, _), !,
%     functor(G0, N, A),
%     throw(error(permission_error(expand,construct,N/A),expand_goal/2)).
expand_goal(G0, G) :-
    \+ constr(G0), !,
    (   callable(G0), goal_expander(G0, [], G0, G)
    ->  true
    ;   G = G0
    ).
% Without expansion.
expand_goal(G0, G) :-
    functor(G0, call, A),
    A @> 0, !,
    G = G0.
% With expansion.
expand_goal(G0, G) :-
    G0 =.. [call|[F|As0]],
    % callable(F),
    F =.. [N|As1],
    append(As1, As0, As),
    G1 =.. [N|As], !,
    expand_goal(G1, G2),
    G = call(G2).
expand_goal((G0,G1), (G2,G3)) :-
    expand_goal(G0, G2),
    expand_goal(G1, G3).
expand_goal((G0;G1), (G2;G3)) :-
    expand_goal(G0, G2),
    expand_goal(G1, G3).
expand_goal((G0->G1), (G2->G3)) :-
    expand_goal(G0, G2),
    expand_goal(G1, G3).
expand_goal(!, !).
expand_goal(true, true).
expand_goal(false, false).

constr(G) :-
    false,
    nonvar(G),
    functor(G, call, A),
    A @> 0,
    arg(1, G, F),
    nonvar(F).
constr((_,_)).
constr((_;_)).
constr((_->_)).
% constr(!).
% constr(true).
% constr(false).

element(Es, E) :-
    member(E, Es).

goal_expander(T, Gs0, G0, G) :-
    call_step(goal_expansion(G0, G1), 2, [goal_expansion(G0, G1)|Gs], []), !,
    (   Gs = []
    ->  true
    ;   throw(error(mode_error(semidet,goal_expansion(G0,_)),goal_expander/2))
    ),
    (   element([G0|Gs0], H), variant(H, G1)
    ->  throw(error(must_progress(T,[G0|Gs0],G1),goal_expander/2))
    % ;   \+ is_body(G1)
    % ->  throw(error(body_error(goal_expansion(G0,G1)),goal_expander/2))
    ;   true
    ),
    goal_expander(T, [G0|Gs0], G1, G).
goal_expander(_T, _Gs0, G, G).

goal_expander(G0, G) :-
    call_step(goal_expansion(G0, G1), 2, [goal_expansion(G0, G1)|Gs], []), !,
    (   Gs = []
    ->  true
    ;   throw(error(mode_error(semidet,goal_expansion(G0,_)),goal_expander/2))
    ),
    % portray_clause(user_error, call_expander(G0,G1)),
    (   variant(G0, G1)
    ->  throw(error(must_progress(goal_expansion(G0,G1)),goal_expander/2))
    % ;   \+ is_body(G1)
    % ->  throw(error(body_error(goal_expansion(G0,G1)),goal_expander/2))
    ;   true
    ),
    goal_expander(G1, G).
goal_expander(G, G).

% call_step(G, S, Gs0, Gs) :-
%     '$call_step'(G, S, Gs0, Gs).

% :- use_module(library(dcgs)).
:- meta_predicate(call_step(0,?,?,?)).
call_step(Goal, Step, S0, S) :-
    % portray_clause(user_error, call_step(Goal,Step)),
    succ(Step0, Step),
    findall(Goal, '@call_step'(Goal, Step0), S0, S).
    % findall(Goal, (call_nth(Goal, Nth), (\+ between(1, Step, Nth) -> !, false ; true)), S0, S).

'@call_step'(Goal, Step) :-
    call_nth(Goal, Nth),
    (   \+ between(1, Step, Nth)
    ->  !
    ;   true
    ).

% Source: https://stackoverflow.com/a/12942551/772868
call_semidet(Goal) :-
   (  call_nth(Goal, 2)
   -> throw(error(mode_error(semidet,Goal),_))
   ;  once(Goal)
   ).

variant(T, U) :-
    subsumes_term(T, U),
    subsumes_term(U, T).

% test
goal_expansion(0, true). % Should not be allowed.
goal_expansion(a, b).
% :- use_module(library(debug)).
% goal_expansion/2 ordering issue.
% No inspection with goal_expansion/2.
% goal_expansion(G, $G) :-
%     G \= ($_).
% goal_expansion(G, *G) :-
%     G \= ($_),
%     G \= (*_).

% no progress
% goal_expansion(G0, G) :-
%     copy_term(G0, G).
% goal_expansion(cc, dd).
% goal_expansion(dd, cc).

:- use_module(library(format), [portray_clause/2]).

goal_expansion(G, _) :-
    portray_clause(user_error, goal-G),
    false.

% goal_expansion(((G0,G1),G), (G0,G1,G)).

head :-
    goal0,
    Goal1,
    goal.

test :-
    expand_goal((G = a,call((G,a)),a), T),
    T = (G = a,call((G,a)),b).
