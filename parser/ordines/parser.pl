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
    state(s(Es,CsVs)),
    { portray_clause(user_output, [Es,CsVs]) }.
print(Term) -->
    state(s(Es,CsVs)),
    { portray_clause(user_output, [Term,Es,CsVs]) }.

read_term([T|Ts0], Ts) --> read_term(T, Ts0, Ts).

read_term(variable(Cs), Ts0, Ts) -->
    state(s(Es,CsVs0), s(Es,CsVs)),
    { variable(Cs, CsVs0, V, CsVs) },
    shift(term(variable,0,side(right),V)),
    read_term(Ts0, Ts).
read_term(float_number(Cs), Ts0, Ts) -->
    shift_number(float_number(Cs)),
    read_term(Ts0, Ts).
read_term(integer(Cs), Ts0, Ts) -->
    shift_number(integer(Cs)),
    read_term(Ts0, Ts).
read_term(name(Cs), Ts0, Ts) -->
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
    shift_name(A, SPs, Ts0),
    read_term(Ts0, Ts).
read_term(double_quoted_list(Cs), Ts0, Ts) -->
    {   prolog_flag(double_quotes, V),
        shift_double_quoted_list(V, Cs, T)
    },
    shift(term(compound,0,side(right),T)),
    read_term(Ts0, Ts).
read_term(open, Ts0, Ts) -->
    shift(term(open,1300,delimiter)),
    read_term(Ts0, Ts).
read_term(open_ct, Ts0, Ts) -->
    shift(term(open_ct,1300,delimiter)),
    read_term(Ts0, Ts).
read_term(close, Ts0, Ts) -->
    reduce(1000),
    (reduce_compound ; reduce_brackets), !,
    read_term(Ts0, Ts).
read_term(open_list, Ts0, Ts) -->
    shift(term(open_list,1300,delimiter)),
    read_term(Ts0, Ts).
read_term(close_list, Ts0, Ts) -->
    reduce_list,
    read_term(Ts0, Ts).
read_term(open_curly, Ts0, Ts) -->
    shift(term(open_curly,1300,delimiter)),
    read_term(Ts0, Ts).
read_term(close_curly, Ts0, Ts) -->
    reduce_curly,
    read_term(Ts0, Ts).
read_term(ht_sep, Ts0, Ts) -->
    reduce(1000),
    shift(term(ht_sep,1000,delimiter)),
    read_term(Ts0, Ts).
read_term(comma, Ts0, Ts) -->
    reduce(1000),
    shift(term(atom,1000,xfy,',')),
    read_term(Ts0, Ts).
read_term(end, Ts, Ts) -->
    % print("End"),
    reduce(1400),
    state(s([_],_)).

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

% operator(P) -->
%     { prolog_operator(P1, S, '|'), P1 @> 1000 },
%     pshift(
%         [   term(_,P0,side(_),T0),
%             term(ht_sep,1000,delimiter),
%             term(_,P2,side(Side0),T2)
%         ],
%         term(compound,P1,side(Side),T)
%     ),
%     { validate(P, S, P1, Side0, P2, P0, Side) }, !,
%     { T =.. ['|',T2,T0] }.
operator(P) -->
    pshift(
        [term(_,P0,side(_),T0),term(atom,P1,S,A),term(_,P2,side(Side0),T2)],
        term(compound,P1,side(Side),T)
    ),
    { validate(P, S, P1, Side0, P2, P0, Side) }, !,
    { T =.. [A,T2,T0] }.
operator(_) -->
    pshift(
        [term(atom,P0,S,A),term(_,P1,side(Side0),T1)],
        term(compound,P0,side(Side),T)
    ),
    { validate(_, S, P0, Side0, P1, Side) }, !,
    { T =.. [A,T1] }.
operator(P) -->
    pshift(
        [term(_,P0,side(_),T0),term(atom,P1,S,A)],
        term(compound,P1,side(Side),T)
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

pop(E) --> state(s([E|Es],CsVs), s(Es,CsVs)).

pshift(Es0, E) -->
    state(s(Es1,CsVs), s([E|Es],CsVs)),
    { list_append(Es0, Es, Es1) }.

shift(E) --> state(s(Es,CsVs), s([E|Es],CsVs)).

neg_sign -->
    state(s([term(atom,_,S,-)|_],_)),
    { list_element([term(_),fy,fx], S) }.

shift_number(float_number(Cs)) -->
    neg_sign, !,
    pshift([term(atom,_,_,-)], term(number,0,side(right),N)),
    { number_chars(N, [-|Cs]) }.
shift_number(float_number(Cs)) -->
    { number_chars(N, Cs) },
    shift(term(number,0,side(right),N)).
shift_number(integer(Cs)) -->
    neg_sign, !,
    pshift([term(atom,_,_,-)], term(number,0,side(right),N)),
    { number_chars(N, [-|Cs]) }.
shift_number(integer(Cs)) -->
    { number_chars(N, Cs) },
    shift(term(number,0,side(right),N)).

shift_name(A, [], _) -->
    shift(term(atom,0,side(right),A)).
shift_name(A, [S-P], _) -->
    !,
    reduce(P),
    shift(term(atom,P,S,A)).
shift_name(A, [_,S-P], [open_ct|_]) -->
    !,
    reduce(P),
    shift(term(atom,P,S,A)).
shift_name(A, [S-P,_], _) -->
    state(s([],_)),
    !,
    shift(term(atom,P,S,A)).
shift_name(A, [_,S-P], _) -->
    reduce(P),
    state(s([term(_,_,side(_),_)|_],_)),
    !,
    shift(term(atom,P,S,A)).
shift_name(A, [S-P,_-P0], _) -->
    reduce(P0),
    shift(term(atom,P,S,A)).

shift_double_quoted_list(chars, Cs, Cs).
shift_double_quoted_list(codes, Cs, Ls) :-
    list_map(char_code, Cs, Ls).
shift_double_quoted_list(atom, Cs, A) :-
    atom_chars(A, Cs).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Reduce.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

reduce(_) --> state(s([],_)), !.
reduce(_) --> state(s([_],_)), !.
reduce(P) --> operator(P), !, reduce(P).
reduce(_) --> [].

list(Ts) --> '@last'(Ts0), exp(T), '@list'([T|Ts0], Ts).

'@list'(Ts, Ts) --> [term(open_list,1300,delimiter)].
'@list'(Ts0, Ts) --> [term(atom,1000,xfy,',')], exp(T), '@list'([T|Ts0], Ts).

'@last'(T) --> exp(T), [term(ht_sep,1000,delimiter)].
'@last'([]), [T] --> [T], { dif(T, term(ht_sep,1000,delimiter)) }.

reduce_list -->
    pshift([term(open_list,1300,delimiter)], term(atom,0,side(right),[])),
    !.
reduce_list -->
    reduce(1000),
    state(s(Es0,CsVs), s(Es,CsVs)),
    { once(phrase(list(T), Es0, Es)) },
    shift(term(compound,0,side(right),T)).

exp(T) --> [term(_,P,side(_),T)], { P @< 1000 }.
exp(T) --> [term(atom,P,_,T)], { P @> 0 }.

args(Ts) --> exp(T), '@args'([T], Ts).

'@args'(Ts, Ts) --> [term(open_ct,1300,delimiter)].
'@args'(Ts0, Ts) --> [term(atom,1000,xfy,',')], exp(T), '@args'([T|Ts0], Ts).

reduce_compound -->
    state(s(Es0,CsVs),s([E|Es],CsVs)),
    {   phrase(args(As), Es0, [term(atom,_,S,A)|Es1]),
        check(S, Es1),
        Es = Es1,
        E = term(compound,0,side(right),T),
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
    reduce(1300),
    pshift(
        [term(_,_,_,T),term(D,1300,delimiter)],
        term(compound,0,side(right),T)
    ),
    { once(list_element([open,open_ct], D)) }.

reduce_curly -->
    pshift([term(open_curly,1300,delimiter)], term(atom,0,side(right),{})),
    !.
reduce_curly -->
    reduce(1300),
    pshift(
        [term(_,_,_,T),term(open_curly,1300,delimiter)],
        term(compound,0,side(right),T)
    ).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- include("lexer").

parse(Es, Qs, Ts0, Ts) :-
    Qs = [s([],[])|_],
    phrase(read_term(Ts0, Ts), Qs, [s(Es,CsVs)]).
    % phrase(read_term(s([],[]), s(Es,CsVs)), Ts0, Ts).

prolog_operator(1200, xfx, :-).
prolog_operator(1200,  fx, :-).
prolog_operator(1200,  fx, ?-).
prolog_operator(1105, xfy, '|').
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
