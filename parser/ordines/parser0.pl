:- library("format").
:- library("dcg").
:- library("list").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    States.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(S), [S] --> [S].
state(S0, S), [S] --> [S0,S].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Parser.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

print -->
    state(s([T|_],Ss,CsVs)),
    { portray_clause(user_output, [[T|_],Ss,CsVs]) }.
print(Cs0) -->
    state(s([T|_],Ss,CsVs)),
    { portray_clause(user_output, [Cs0,[T|_],Ss,CsVs]) }.

read_term -->
    lookahead(end), !,
    print("End"),
    reduce(1400),
    accept.
read_term -->
    lookahead(T), { dif(T, end) },
    % print("Shift"),
    shift, read_term.

accept --> state(s([end],[_],_)), !.
accept -->
    print("End"), { false }.
    % { throw(error(reduction(incomplete),read_term//0)) }.

lookahead(T) --> state(s([T|_],_,_)).



% term_type: atom, number, variable, compound, open, open_ct, open_list, open_curly.
% ex_specifier: term(right), term(left), delimiter, xfx, xfy, yfx, fx, fy, yf, xf.
%
% term_type priority ex_specifier term

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Operator.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

validate(Q, xfx, P, _, P0, P1, left) :-
    P @=< Q, P0 @< P, P1 @< P.
validate(Q, yfx, P, _, P0, P1, left) :-
    P @=< Q, P0 @< P, P1 @< P.
validate(Q, yfx, P, left, P0, P1, left) :-
    P @=< Q, P0 = P, P1 @< P.
validate(Q, xfy, P, _, P0, P1, right) :-
    P @< Q, P0 @< P, P1 @=< P.

validate(_, yf, P, _, P0, left) :-
    P0 @< P.
validate(_, yf, P, left, P0, left) :-
    P0 = P.
validate(_, xf, P, _, P0, left) :-
    P0 @< P.
validate(Q, fy, P, _, P0, right) :-
    P @< Q, P0 @=< P.
validate(Q, fx, P, _, P0, left) :-
    P @=< Q, P0 @< P.

operator(P) -->
    state(
        s(
            Ts,
            [   xterm(_,P0,term(_),T0),
                xterm(atom,P1,S,A),
                xterm(_,P2,term(Side0),T2)
            |   Ss
            ],
            CsVs
        ),
        s(Ts,[xterm(compound,P1,term(Side),T)|Ss],CsVs)
    ),
    { validate(P, S, P1, Side0, P2, P0, Side) }, !,
    { T =.. [A,T2,T0] }.
operator(_) -->
    state(
        s(Ts,[xterm(atom,P0,S,A),xterm(_,P1,term(Side0),T1)|Ss],CsVs),
        s(Ts,[xterm(compound,P0,term(Side),T)|Ss],CsVs)
    ),
    { validate(_, S, P0, Side0, P1, Side) }, !,
    { T =.. [A,T1] }.
operator(P) -->
    state(
        s(Ts,[xterm(_,P0,term(_),T0),xterm(atom,P1,S,A)|Ss],CsVs),
        s(Ts,[xterm(compound,P1,term(Side),T)|Ss],CsVs)
    ),
    { validate(P, S, P1, _, P0, Side) }, !,
    { T =.. [A,T0] }.

variable(Cs, _, _, _) :-
    \+ ground(Cs), !,
    throw(error(instantiation_error,variable/4)).
variable(Cs, CsVs0, _, CsVs) :-
    Cs = "_", !,
    CsVs = CsVs0.
variable(Cs, CsVs0, V, CsVs) :-
    list_element(CsVs0, Cs-V), !,
    CsVs = CsVs0.
variable(Cs, CsVs, V, [Cs-V|CsVs]).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Shift.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

shift_name(A, []) -->
    state(s(Ts,Ss,CsVs), s(Ts,[xterm(atom,0,term(right),A)|Ss],CsVs)).
shift_name(A, [S-P]) --> !,
    reduce(P),
    state(s(Ts,Ss,CsVs), s(Ts,[xterm(atom,P,S,A)|Ss],CsVs)).
shift_name(A, [_,S-P]) -->
    lookahead(open_ct), !,
    reduce(P),
    state(s(Ts,Ss,CsVs), s(Ts,[xterm(atom,P,S,A)|Ss],CsVs)).
shift_name(A, [S-P,_]) -->
    state(s(_,[],_)), !,
    state(s(Ts,Ss,CsVs), s(Ts,[xterm(atom,P,S,A)|Ss],CsVs)).
shift_name(A, [_,S-P]) -->
    reduce(P),
    state(s(_,[xterm(_,_,term(_),_)|_],_)), !,
    state(s(Ts,Ss,CsVs), s(Ts,[xterm(atom,P,S,A)|Ss],CsVs)).
shift_name(A, [S-P,_-P0]) -->
    reduce(P0),
    state(s(Ts,Ss,CsVs), s(Ts,[xterm(atom,P,S,A)|Ss],CsVs)).

shift_double_quoted_list(chars, Cs) -->
    state(
        s(Ts,Ss,CsVs),
        s(Ts,[xterm(compound,0,term(right),Cs)|Ss],CsVs)
    ).
shift_double_quoted_list(codes, Cs) -->
    { list_map(char_code, Cs, Ds) },
    state(
        s(Ts,Ss,CsVs),
        s(Ts,[xterm(compound,0,term(right),Ds)|Ss],CsVs)
    ).
shift_double_quoted_list(atom, Cs) -->
    { atom_chars(A, Cs) },
    state(s(Ts,Ss,CsVs), s(Ts,[xterm(atom,0,term(right),A)|Ss],CsVs)).


shift --> state(s([name(Cs)|Ts],Ss,CsVs), s(Ts,Ss,CsVs)), !,
    {   atom_chars(A, Cs),
        findall(S-P, current_op(P, S, A), SPs0),
        sort(SPs0, SPs)
    },
    shift_name(A, SPs).
shift -->
    state(
        s([variable(Cs)|Ts],Ss,CsVs0),
        s(Ts,[xterm(variable,0,term(right),V)|Ss],CsVs)
    ), !,
    { variable(Cs, CsVs0, V, CsVs) }.
shift -->
    { list_element([term(_),fy,fx], S) },
    state(
        s([integer(Cs)|Ts],[xterm(atom,_,S,-)|Ss],CsVs),
        s(Ts,[xterm(number,0,term(right),N)|Ss],CsVs)
    ), !,
    { number_chars(N, [-|Cs]) }.
shift -->
    state(
        s([integer(Cs)|Ts],Ss,CsVs),
        s(Ts,[xterm(number,0,term(right),N)|Ss],CsVs)
    ), !,
    { number_chars(N, Cs) }.
shift -->
    { list_element([term(_),fy,fx], S) },
    state(
        s([float_number(Cs)|Ts],[xterm(atom,_,S,-)|Ss],CsVs),
        s(Ts,[xterm(number,0,term(right),N)|Ss],CsVs)
    ), !,
    { number_chars(N, [-|Cs]) }.
shift -->
    state(
        s([float_number(Cs)|Ts],Ss,CsVs),
        s(Ts,[xterm(number,0,term(right),N)|Ss],CsVs)
    ), !,
    { number_chars(N, Cs) }.
shift -->
    state(s([double_quoted_list(Ls)|Ts],Ss,CsVs), s(Ts,Ss,CsVs)),
    { current_prolog_flag(double_quotes, V) },
    shift_double_quoted_list(V, Ls).
shift -->
    state(
        s([open|Ts],Ss,CsVs),
        s(Ts,[xterm(open,1300,delimiter)|Ss],CsVs)
    ), !.
shift -->
    state(
        s([open_ct|Ts],Ss,CsVs),
        s(Ts,[xterm(open_ct,1300,delimiter)|Ss],CsVs)
    ), !.
shift -->
    state(s([close|Ts],Ss,CsVs), s(Ts,Ss,CsVs)),
    reduce_compound, !.
shift -->
    state(s([close|Ts],Ss,CsVs), s(Ts,Ss,CsVs)), !,
    reduce_brackets.
shift -->
    state(
        s([open_list|Ts],Ss,CsVs),
        s(Ts,[xterm(open_list,1300,delimiter)|Ss],CsVs)
    ), !.
shift -->
    state(s([close_list|Ts],Ss,CsVs), s(Ts,Ss,CsVs)), !,
    reduce_list.
shift -->
    state(
        s([open_curly|Ts],Ss,CsVs),
        s(Ts,[xterm(open_curly,1300,delimiter)|Ss],CsVs)
    ), !.
shift -->
    state(s([close_curly|Ts],Ss,CsVs), s(Ts,Ss,CsVs)), !,
    reduce_curly.
shift -->
    lookahead(ht_sep), !,
    reduce(1000),
    state(
        s([ht_sep|Ts],Ss,CsVs),
        s(Ts,[xterm(ht_sep,1000,delimiter)|Ss],CsVs)
    ).
shift -->
    lookahead(comma), !,
    reduce(1000),
    state(s([comma|Ts],Ss,CsVs), s(Ts,[xterm(atom,1000,xfy,',')|Ss], CsVs)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Reduce.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

reduce(_) --> state(s(_,[],_)), !.
reduce(_) --> state(s(_,[_],_)), !.
reduce(P) --> operator(P), !, reduce(P).
/*
reduce(P) -->
    { current_op(P1, S, '|'), P1 @> 1000 },
    state(
        s(Ts,[T0,xterm(ht_sep,1000,delimiter),T1|Ss0],CsVs),
        s(Ts,[T1|Ss0],CsVs)
    ),
    {   xterm(_,P0,term(_),_) = T0, xterm(_,P2,term(Side0),_) = T1,
        validate(P, S, P1, Side0, P2, P0, _)
    }, !,
    reduce(P1), !,
    state(
        s(Ts,Ss,CsVs),
        s(Ts,[T0,xterm(atom,P1,S,'|')|Ss],CsVs) % Atom-like.
    ),
    reduce(P).
% */
reduce(_) --> [].

list(Ts) --> last_(Ts0), exp(T), list_([T|Ts0], Ts).

list_(Ts, Ts) --> [xterm(open_list,1300,delimiter)].
list_(Ts0, Ts) --> [xterm(atom,1000,xfy,',')], exp(T), list_([T|Ts0], Ts).

last_(T) --> exp(T), [xterm(ht_sep,1000,delimiter)], !.
last_([]) --> [].

reduce_list -->
    state(
        s(Ts,[xterm(open_list,1300,delimiter)|Ss],CsVs),
        s(Ts,[xterm(atom,0,term(right),[])|Ss],CsVs)
    ), !.
reduce_list -->
    reduce(1000),
    state(s(Ts,Ss0,CsVs), s(Ts,[xterm(compound,0,term(right),T)|Ss],CsVs)),
    { once(phrase(list(T), Ss0, Ss)) }.

exp(T) --> [xterm(_,P,term(_),T)], { P @< 1000 }.
exp(T) --> [xterm(atom,P,_,T)], { P @> 0 }.

args(Ts) --> exp(T), args_([T], Ts).

args_(Ts, Ts) --> [xterm(open_ct,1300,delimiter)].
args_(Ts0, Ts) --> [xterm(atom,1000,xfy,',')], exp(T), args_([T|Ts0], Ts).

reduce_compound -->
    reduce(1000),
    state(
        s(Ts,Ss0,CsVs),
        s(Ts,[xterm(compound,0,term(right),T)|Ss],CsVs)
    ),
    {   phrase(args(As), Ss0, [xterm(atom,_,S,A)|Ss]),
        check(S, Ss),
        T =.. [A|As]
    }.

check(S, _) :-
    \+ list_element([xfx,xfy,yfx], S).
check(_, []).
check(_, [xterm(_,_,_)|_]). % delimiter
check(_, [xterm(_,_,S,_)|_]) :-
    list_element([xfx,xfy,yfx,fx,fy,xf,yf], S).

reduce_brackets -->
    reduce(1300),
    { list_element([open,open_ct], D) },
    state(
        s(Ts,[xterm(_,_,_,T),xterm(D,1300,delimiter)|Ss],CsVs),
        s(Ts,[xterm(compound,0,term(right),T)|Ss],CsVs) % Treat it like.
    ), !.

reduce_curly -->
    state(
        s(Ts,[xterm(open_curly,1300,delimiter)|Ss],CsVs),
        s(Ts,[xterm(atom,0,term(right),{})|Ss],CsVs)
    ), !.
reduce_curly -->
    reduce(1300),
    state(
        s(Ts,[xterm(_,_,_,T),xterm(open_curly,1300,delimiter)|Ss],CsVs),
        s(Ts,[xterm(compound,0,term(right),{T})|Ss],CsVs)
    ), !.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- include("lexer").

parse(Cs, Ss0, S) :-
    phrase(tokens(Ts), Cs),
    Ss0 = [s(Ts,[],[])|_],
    phrase(read_term, Ss0, [S]).

parse(Es, Ss, Ts0, Ts) :-
    Ss = [s(Ts0,[],[])|_],
    phrase(read_term, Ss, [s([end|Ts],Es,CsVs)]).

current_prolog_flag(double_quotes, chars).

current_op(1200, xfx, :-).
current_op(1200,  fx, :-).
current_op(1200,  fx, ?-).
current_op(1100, xfy, ;).
current_op(1000, xfy, ',').
current_op(1200, xfx, -->).
current_op( 900,  fy, \+).
current_op( 700, xfx, =).
current_op( 700, xfx, =..).
current_op( 700, xfx, @<).
current_op( 700, xfx, @=<).
current_op( 700, xfx, @>).
current_op( 700, xfx, @>=).
current_op( 500, yfx, -).
current_op( 400, yfx, /).
current_op( 200,  fy, -).
current_op(_, _, _) :-
    false.
