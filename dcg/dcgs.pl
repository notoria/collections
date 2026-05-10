:- include("phrase.pl").

:- op(1200,xfx,-->).

% dcg_rule/2 expands a DCG rule into a Prolog rule, when no error
% condition is satisfied.

:- op(1105,xfy,'|').

dcg_rule(( NonTerminal, Terminals --> GRBody ), ( Head :- Body )) :-
   dcg_non_terminal(NonTerminal, S0,S, Head),
   dcg_body(GRBody, S0,S1, Goal1),
   dcg_terminals(Terminals, S, S1, Goal2),
   Body = ( Goal1, Goal2 ).
dcg_rule(( NonTerminal --> GRBody ), ( Head :- Body )) :-
   NonTerminal \= ( _, _ ),
   dcg_non_terminal(NonTerminal, S0,S, Head),
   dcg_body(GRBody, S0,S, Body).

dcg_non_terminal(NonTerminal, S0,S, Goal) :-
   NonTerminal =.. NonTerminalU,
   '$list_append'(NonTerminalU,[S0,S], GoalU), % as defined in the Prolog prologue
   Goal =.. GoalU.

dcg_terminals(Terminals, S0,S, S0 = List) :-
   '$list_append'(Terminals, S, List).

dcg_body(Var, S0,S, Body) :-
   variable(Var),
   Body = phrase(Var, S0,S).
dcg_body(GRBody, S0,S, Body) :-
   nonvariable(GRBody),
   dcg_constr(GRBody),
   dcg_cbody(GRBody, S0,S, Body).
dcg_body(NonTerminal, S0,S, Goal) :-
   nonvariable(NonTerminal),
   \+ dcg_constr(NonTerminal),
   NonTerminal \= ( _ -> _ ),
   NonTerminal \= ( \+ _ ),
   dcg_non_terminal(NonTerminal, S0,S, Goal).

dcg_constr([]).        % 7.14.1
dcg_constr([_|_]).     % 7.14.2 - terminal sequence
dcg_constr(( _, _ )).  % 7.14.3 - concatenation
dcg_constr(( _ ; _ )). % 7.14.4 - alternative
                       % 7.14.5 - if-then-else
dcg_constr(( _'|'_ )). % 7.14.6 - alternative
dcg_constr({_}).       % 7.14.7
dcg_constr(call(_)).   % 7.14.8
dcg_constr(phrase(_)). % 7.14.9
dcg_constr(!).         % 7.14.10
dcg_constr(\+ _).    % 7.14.11 - not (existence impl. defined)
dcg_constr((_->_)).  % 7.14.12 - if-then (existence impl. defined)

dcg_cbody([], S0,S, S0 = S ).
dcg_cbody([T|Ts], S0,S, Goal) :-
   dcg_terminals([T|Ts], S0,S, Goal).
dcg_cbody(( GRFirst, GRSecond ), S0,S, ( First, Second )) :-
   dcg_body(GRFirst, S0,S1, First),
   dcg_body(GRSecond, S1,S, Second).
dcg_cbody(( GREither ; GROr ), S0,S, ( Either ; Or )) :-
   \+ subsumes(( _ -> _ ),GREither),
   dcg_body(GREither, S0,S, Either),
   dcg_body(GROr, S0,S, Or).
dcg_cbody(( GRCond ; GRElse ), S0,S, ( Cond ; Else )) :-
   subsumes(( _GRIf -> _GRThen ), GRCond),
   dcg_cbody(GRCond, S0,S, Cond),
   dcg_body(GRElse, S0,S, Else).
dcg_cbody(( GREither '|' GROr ), S0,S, ( Either ; Or )) :-
   dcg_body(GREither, S0,S, Either),
   dcg_body(GROr, S0,S, Or).
dcg_cbody({Goal}, S0,S, ( Goal, S0 = S )).
dcg_cbody(call(Cont), S0,S, call(Cont, S0,S)).
dcg_cbody(phrase(Body), S0,S, phrase(Body, S0,S)).
dcg_cbody(!, S0,S, ( !, S0 = S )).
% dcg_cbody(\+ GRBody, S0,S, ( \+ phrase(GRBody,S0,_), S0 = S )).
dcg_cbody(\+ GRBody, _,_, _) :-
   throw(error(representation_error(dcg),_)).
dcg_cbody(( GRIf -> GRThen ), S0,S, ( If -> Then )) :-
   dcg_body(GRIf, S0,S1, If),
   dcg_body(GRThen, S1,S, Then).


term_expansion(T0, [T|Ts], Ts) :-
    nonvariable(T0),
    dcg_rule(T0, T).
