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
    state(s([T|_],Es,CsVs)),
    { portray_clause(user_output, [[T|_],Es,CsVs]) }.
print(Term) -->
    state(s([T|_],Es,CsVs)),
    { portray_clause(user_output, [Term,[T|_],Es,CsVs]) }.

read_term -->
    lookahead(end), !,
    % print("End"),
    reduce(1400),
    accept.
read_term -->
    lookahead(T), { dif(T, end) },
    % print("Shift"),
    shift, read_term.

accept --> state(s([end|_],[_],_)), !.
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
            [   term(_,P0,side(_),T0),
                term(atom,P1,S,A),
                term(_,P2,side(Side0),T2)
            |   Es
            ],
            CsVs
        ),
        s(Ts,[term(compound,P1,side(Side),T)|Es],CsVs)
    ),
    { validate(P, S, P1, Side0, P2, P0, Side) }, !,
    { T =.. [A,T2,T0] }.
operator(_) -->
    state(
        s(Ts,[term(atom,P0,S,A),term(_,P1,side(Side0),T1)|Es],CsVs),
        s(Ts,[term(compound,P0,side(Side),T)|Es],CsVs)
    ),
    { validate(_, S, P0, Side0, P1, Side) }, !,
    { T =.. [A,T1] }.
operator(P) -->
    state(
        s(Ts,[term(_,P0,side(_),T0),term(atom,P1,S,A)|Es],CsVs),
        s(Ts,[term(compound,P1,side(Side),T)|Es],CsVs)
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
    state(s([name(_)|Ts],Es,CsVs),s(Ts,[term(atom,0,side(right),A)|Es],CsVs)).
shift_name(A, [S-P]) --> !,
    reduce(P),
    state(s([name(_)|Ts],Es,CsVs), s(Ts,[term(atom,P,S,A)|Es],CsVs)).
shift_name(A, [_,S-P]) -->
    state(s([name(_),open_ct|_],_,_)), !,
    reduce(P),
    state(s([name(_)|Ts],Es,CsVs), s(Ts,[term(atom,P,S,A)|Es],CsVs)).
shift_name(A, [S-P,_]) -->
    state(s(_,[],_)), !,
    state(s([name(_)|Ts],Es,CsVs), s(Ts,[term(atom,P,S,A)|Es],CsVs)).
shift_name(A, [_,S-P]) -->
    reduce(P),
    state(s(_,[term(_,_,side(_),_)|_],_)), !,
    state(s([name(_)|Ts],Es,CsVs), s(Ts,[term(atom,P,S,A)|Es],CsVs)).
shift_name(A, [S-P,_-P0]) -->
    reduce(P0),
    state(s([name(_)|Ts],Es,CsVs), s(Ts,[term(atom,P,S,A)|Es],CsVs)).

shift_double_quoted_list(chars, Cs, Cs).
shift_double_quoted_list(codes, Cs, Ls) :-
    list_map(char_code, Cs, Ls).
shift_double_quoted_list(atom, Cs, A) :-
    atom_chars(A, Cs).


shift -->
    % state(s([name(_)|Ts],Es,CsVs), s(Ts,[term(atom,P,S,A)|Es],CsVs)), !,
    lookahead(name(Cs)), !,
    {   atom_chars(A, Cs),
        Ps = [fx-0,fy-0,xfx-1,xfy-1,yfx-1,xf-1,yf-1],
        findall(
            K-(S-P),
            (   prolog_operator(P, S, A),
                list_element(Ps, S-K)
            ),
            KSPs0
        ),
        sort(KSPs0, KSPs),
        % [Pre, (In | Post)]
        list_map(term_arg0(1), KSPs, SPs)
    },
    shift_name(A, SPs).
shift -->
    state(
        s([variable(Cs)|Ts],Es,CsVs0),
        s(Ts,[term(variable,0,side(right),V)|Es],CsVs)
    ), !,
    { variable(Cs, CsVs0, V, CsVs) }.
shift -->
    { list_element([term(_),fy,fx], S) },
    state(
        s([integer(Cs)|Ts],[term(atom,_,S,-)|Es],CsVs),
        s(Ts,[term(number,0,side(right),N)|Es],CsVs)
    ), !,
    { number_chars(N, [-|Cs]) }.
shift -->
    state(
        s([integer(Cs)|Ts],Es,CsVs),
        s(Ts,[term(number,0,side(right),N)|Es],CsVs)
    ), !,
    { number_chars(N, Cs) }.
shift -->
    { list_element([term(_),fy,fx], S) },
    state(
        s([float_number(Cs)|Ts],[term(atom,_,S,-)|Es],CsVs),
        s(Ts,[term(number,0,side(right),N)|Es],CsVs)
    ), !,
    { number_chars(N, [-|Cs]) }.
shift -->
    state(
        s([float_number(Cs)|Ts],Es,CsVs),
        s(Ts,[term(number,0,side(right),N)|Es],CsVs)
    ), !,
    { number_chars(N, Cs) }.
shift -->
    state(
        s([double_quoted_list(Cs)|Ts],Es,CsVs),
        s(Ts,[term(compound,0,side(right),T)|Es],CsVs)
    ),
    {   prolog_flag(double_quotes, V),
        shift_double_quoted_list(V, Cs, T)
    }.
shift -->
    state(
        s([open|Ts],Es,CsVs),
        s(Ts,[term(open,1300,delimiter)|Es],CsVs)
    ), !.
shift -->
    state(
        s([open_ct|Ts],Es,CsVs),
        s(Ts,[term(open_ct,1300,delimiter)|Es],CsVs)
    ), !.
shift -->
    lookahead(close),
    reduce_compound, !.
shift -->
    lookahead(close), !,
    reduce_brackets.
shift -->
    state(
        s([open_list|Ts],Es,CsVs),
        s(Ts,[term(open_list,1300,delimiter)|Es],CsVs)
    ), !.
shift -->
    state(s([close_list|Ts],Es,CsVs), s(Ts,Es,CsVs)), !,
    reduce_list.
shift -->
    state(
        s([open_curly|Ts],Es,CsVs),
        s(Ts,[term(open_curly,1300,delimiter)|Es],CsVs)
    ), !.
shift -->
    state(s([close_curly|Ts],Es,CsVs), s(Ts,Es,CsVs)), !,
    reduce_curly.
shift -->
    lookahead(ht_sep), !,
    reduce(1000),
    state(
        s([ht_sep|Ts],Es,CsVs),
        s(Ts,[term(ht_sep,1000,delimiter)|Es],CsVs)
    ).
shift -->
    lookahead(comma), !,
    reduce(1000),
    state(s([comma|Ts],Es,CsVs), s(Ts,[term(atom,1000,xfy,',')|Es], CsVs)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Reduce.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

reduce(_) --> state(s(_,[],_)), !.
reduce(_) --> state(s(_,[_],_)), !.
reduce(P) --> operator(P), !, reduce(P).
/*
reduce(P) -->
    { prolog_operator(P1, S, '|'), P1 @> 1000 },
    state(
        s(Ts,[T0,term(ht_sep,1000,delimiter),T1|Es0],CsVs),
        s(Ts,[T1|Es0],CsVs)
    ),
    {   term(_,P0,side(_),_) = T0, term(_,P2,side(Side0),_) = T1,
        validate(P, S, P1, Side0, P2, P0, _)
    }, !,
    reduce(P1), !,
    state(
        s(Ts,Es,CsVs),
        s(Ts,[T0,term(atom,P1,S,'|')|Es],CsVs) % Atom-like.
    ),
    reduce(P).
% */
reduce(_) --> [].

list(Ts) --> '@last'(Ts0), exp(T), '@list'([T|Ts0], Ts).

'@list'(Ts, Ts) --> [term(open_list,1300,delimiter)].
'@list'(Ts0, Ts) --> [term(atom,1000,xfy,',')], exp(T), '@list'([T|Ts0], Ts).

'@last'(T) --> exp(T), [term(ht_sep,1000,delimiter)].
'@last'([]), [T] --> [T], { dif(T, term(ht_sep,1000,delimiter)) }.

reduce_list -->
    state(
        s(Ts,[term(open_list,1300,delimiter)|Es],CsVs),
        s(Ts,[term(atom,0,side(right),[])|Es],CsVs)
    ), !.
reduce_list -->
    reduce(1000),
    state(s(Ts,Es0,CsVs), s(Ts,[term(compound,0,side(right),T)|Es],CsVs)),
    { once(phrase(list(T), Es0, Es)) }.

exp(T) --> [term(_,P,side(_),T)], { P @< 1000 }.
exp(T) --> [term(atom,P,_,T)], { P @> 0 }.

args(Ts) --> exp(T), '@args'([T], Ts).

'@args'(Ts, Ts) --> [term(open_ct,1300,delimiter)].
'@args'(Ts0, Ts) --> [term(atom,1000,xfy,',')], exp(T), '@args'([T|Ts0], Ts).

reduce_compound -->
    reduce(1000),
    state(
        s([close|Ts],Es0,CsVs),
        s(Ts,[term(compound,0,side(right),T)|Es],CsVs)
    ),
    {   phrase(args(As), Es0, [term(atom,_,S,A)|Es]),
        % \+ call_nth(check(S, Es), 2),
        check(S, Es),
        T =.. [A|As]
    }.

check(S, _) :-
    atom(S),
    \+ list_element([xfx,xfy,yfx], S).
check(_, []).
check(_, [term(_,_,_)|_]). % delimiter
check(_, [term(_,_,S,_)|_]) :-
    list_element([xfx,xfy,yfx,fx,fy,xf,yf], S).

reduce_brackets -->
    % reduce(1000), % is it required?
    reduce(1300),
    { list_element([open,open_ct], D) },
    state(
        s([close|Ts],[term(_,_,_,T),term(D,1300,delimiter)|Es],CsVs),
        s(Ts,[term(compound,0,side(right),T)|Es],CsVs) % Treat it like.
    ), !.

reduce_curly -->
    state(
        s(Ts,[term(open_curly,1300,delimiter)|Es],CsVs),
        s(Ts,[term(atom,0,side(right),{})|Es],CsVs)
    ), !.
reduce_curly -->
    reduce(1300),
    state(
        s(Ts,[term(_,_,_,T),term(open_curly,1300,delimiter)|Es],CsVs),
        s(Ts,[term(compound,0,side(right),{T})|Es],CsVs)
    ), !.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- include("lexer").

parse(Es, Qs, Ts0, Ts) :-
    Qs = [s(Ts0,[],[])|_],
    phrase(read_term, Qs, [s([end|Ts],Es,CsVs)]).

prolog_operator(1200, xfx, :-).
prolog_operator(1200,  fx, :-).
prolog_operator(1200,  fx, ?-).
prolog_operator(1100, xfy, ;).
prolog_operator(1000, xfy, ',').
prolog_operator(1200, xfx, -->).
prolog_operator( 900,  fy, \+).
prolog_operator( 700, xfx, =).
prolog_operator( 700, xfx, =..).
prolog_operator( 700, xfx, @<).
prolog_operator( 700, xfx, @=<).
prolog_operator( 700, xfx, @>).
prolog_operator( 700, xfx, @>=).
prolog_operator( 500, yfx, -).
prolog_operator( 400, yfx, /).
prolog_operator( 200,  fy, -).
prolog_operator(_, _, _) :-
    false.
