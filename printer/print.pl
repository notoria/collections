:- library("dcg").
:- library("list").

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).


% print(S, T) -->
%     { portray_clause(user_error, T), false }.
print(S, T) -->
    { variable(T) }, !,
    print_variable(S, T).
print(S, T) -->
    { atomic(T) }, !,
    print_atomic(S, T).
print(S, T) -->
    { compound(T) }, !,
    print_compound(S, T).

print_variable(S, T) -->
    {   list_element(S, variable_names(VNs)),
        list_element(VNs, N=V), V == T,
        '$atom_chars'(N, Cs)
    }, !,
    map(identity, Cs).

print_atomic(S, T) -->
    { '$integer'(T) }, !,
    { '$integer_chars'(T, Cs) },
    map(identity, Cs).
print_atomic(S, T) -->
    { '$atom'(T) }, !,
    {   '$atom_chars'(T, Cs0),
        % list_element(S, operators(Ops)),
        % list_element(op(_,Spec,T),
        list_element(S, quote(Q)),
        write_to_chars(T, [quote(Q)], Cs)
    }, !,
    map(identity, Cs).

% print_atom(S, T) -->
%     {   list_element(S, operators(Ops)),
%         list_element(Ops, op(_,Spec,T)),

print_compound(S, T) -->
    { list_element(S, ops(false)) }, !,
    {   T =.. [N|Ts],
        '$atom_chars'(N, Cs0),
        list_element(S, quote(Q)),
        write_to_chars(N, [quote(Q)], Cs)
    }, !,
    map(identity, Cs), "(", print_args(S, Ts), ")".
print_compound(S, T) -->
    {   list_element(S, ops(true)),
        '$term_functor'(T, N, A),
        between(1, 2, A),
        list_element(S, operators(Ops)),
        list_element(S, sp(_,P0)),
        list_element(Ops, op(P,Spec,N)),
        list_element([xfx-2,xfy-2,yfx-2,xf-1,yf-1,fx-1,fy-1], Spec-A),
        T =.. Ts
    }, !,
    open(P0, P),
    print_operator(Spec, _, P, S, Ts),
    close(P0, P).
print_compound(S, T) -->
    { list_element(S, ops(true)) },
    {   T =.. [N|Ts],
        '$atom_chars'(N, Cs0),
        list_element(S, quote(Q)),
        write_to_chars(N, [quote(Q)], Cs)
    }, !,
    map(identity, Cs), "(", print_args(S, Ts), ")".

print_args(S0, [T|Ts]) -->
    { list_select(sp(_,_), S0, S1), S = [sp(xfx,999)|S1] },
    print(S, T), map(print_arg(S), Ts).

print_arg(S, T) -->
    ",", print(S, T).

open(P0, P) --> { P0 @< P }, !, "(".
open(P0, P) --> [].
close(P0, P) --> { P0 @< P }, !, ")".
close(P0, P) --> [].

print_operator(xfx, _, P, S0, [N,T0,T1]) -->
    {   list_select(sp(_,_), S0, S),
        succ(P0, P),
        phrase(print([sp(xfx,P0)|S], T0), Cs0),
        phrase(print([sp(xfx,P0)|S], T1), Cs1),
        list_element(S, quote(Q)),
        write_to_chars(N, [quote(Q)], Cs)
    },
    map(identity, Cs0),
    separate(Cs0, Cs),
    map(identity, Cs),
    separate(Cs, Cs1),
    map(identity, Cs1).
print_operator(xfy, _, P, S0, [',',T0,T1]) -->
    !,
    {   list_select(sp(Spec,Pri), S0, S),
        succ(P0, P),
        phrase(print([sp(xfy,P0)|S], T0), Cs0),
        phrase(print([sp(xfy,P)|S], T1), Cs1)
    },
    map(identity, Cs0),
    ",",
    map(identity, Cs1).
print_operator(xfy, _, P, S0, [N,T0,T1]) -->
    {   list_select(sp(Spec,Pri), S0, S),
        succ(P0, P),
        phrase(print([sp(xfy,P0)|S], T0), Cs0),
        phrase(print([sp(xfy,P)|S], T1), Cs1),
        list_element(S, quote(Q)),
        write_to_chars(N, [quote(Q)], Cs)
    },
    yf_open(Spec, Pri, P),
    map(identity, Cs0),
    separate(Cs0, Cs),
    map(identity, Cs),
    separate(Cs, Cs1),
    map(identity, Cs1),
    yf_close(Spec, Pri, P).
print_operator(yfx, _, P, S0, [N,T0,T1]) -->
    {   list_select(sp(_,_), S0, S),
        succ(P0, P),
        phrase(print([sp(yfx,P)|S], T0), Cs0),
        phrase(print([sp(yfx,P0)|S], T1), Cs1),
        list_element(S, quote(Q)),
        write_to_chars(N, [quote(Q)], Cs)
    },
    map(identity, Cs0),
    separate(Cs0, Cs),
    map(identity, Cs),
    separate(Cs, Cs1),
    map(identity, Cs1).

print_operator(fx, _, P, S0, [N,T0]) -->
    {   list_select(sp(_,_), S0, S),
        succ(P0, P),
        phrase(print([sp(fx,P0)|S], T0), Cs0),
        list_element(S, quote(Q)),
        write_to_chars(N, [quote(Q)], Cs)
    },
    map(identity, Cs),
    separate(Cs, Cs0),
    { phrase(minus_open(N, Cs0), Cs2, Cs0) },
    fz_separate(Cs2),
    minus_open(N, Cs0),
    map(identity, Cs0),
    minus_close(N, Cs0).
print_operator(fy, _, P, S0, [N,T0]) -->
    {   list_select(sp(Spec,Pri), S0, S),
        succ(P0, P),
        phrase(print([sp(fy,P)|S], T0), Cs0),
        list_element(S, quote(Q)),
        write_to_chars(N, [quote(Q)], Cs)
    },
    open(Spec, Pri, P),
    map(identity, Cs),
    separate(Cs, Cs0),
    { phrase(minus_open(N, Cs0), Cs2, Cs0) },
    fz_separate(Cs2),
    minus_open(N, Cs0),
    map(identity, Cs0),
    minus_close(N, Cs0),
    close(Spec, Pri, P).
print_operator(xf, _, P, S0, [N,T0]) -->
    {   list_select(sp(_,_), S0, S),
        succ(P0, P),
        phrase(print([sp(xf,P0)|S], T0), Cs0),
        list_element(S, quote(Q)),
        write_to_chars(N, [quote(Q)], Cs)
    },
    map(identity, Cs0),
    separate(Cs0, Cs),
    map(identity, Cs).
print_operator(yf, _, P, S0, [N,T0]) -->
    {   list_select(sp(_,_), S0, S),
        succ(P0, P),
        phrase(print([sp(yf,P)|S], T0), Cs0),
        list_element(S, quote(Q)),
        write_to_chars(N, [quote(Q)], Cs)
    },
    map(identity, Cs0),
    separate(Cs0, Cs),
    map(identity, Cs).

separate(Cs0, [C|_]) -->
    {   list_last(Cs0, C0),
        list_map(
            list_element("_abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"),
            [C0,C]
        )
    }, !,
    " ".
separate(Cs0, [C|_]) -->
    {   list_last(Cs0, C0),
        list_map(list_element("#$&'*+-./:<=>?@\\^`~"), [C0,C])
    }, !,
    " ".
separate(Cs0, [C|_]) -->
    { list_last(Cs0, C0), list_element([C0, C], '''') }, !,
    " ".
% separate(Cs0, [''''|_]) -->
%     { list_last(Cs0, '0') }, !,
%     " ".
separate(_, _) --> [].

fz_separate(['('|_]) --> !, " ".
fz_separate(_) --> [].

minus_open(-, [C|_]) --> { list_element("0123456789", C) }, !, "(".
minus_open(_, _) --> [].

minus_close(-, [C|_]) --> { list_element("0123456789", C) }, !, ")".
minus_close(_, _) --> [].

yf_open(yf, P, P) --> !, "(".
yf_open(_, _, _) --> [].

yf_close(yf, P, P) --> !, ")".
yf_close(_, _, _) --> [].

open(S, P, P) --> { list_element([yfx,yf], S) }, !, "(".
open(_, _, _) --> [].

close(S, P, P) --> { list_element([yfx,yf], S) }, !, ")".
close(_, _, _) --> [].

test :-
    Ops = [
        op(1200, xfx, :-),
        op(1200, xfx, -->),
        op(1200,  fx, ?-),
        op(1200,  fx, :-),
        op(1100, xfy, ;),
        op(1050, xfy, ->),
        op(1000, xfy, ','),
        op(900,  fy, \+),
        op(700, xfx, =),
        op(700, xfx, \=),
        op(700, xfx, =..),
        op(700, xfx, ==),
        op(700, xfx, \==),
        op(700, xfx, @=),
        op(700, xfx, @\=),
        op(700, xfx, @<),
        op(700, xfx, @>),
        op(700, xfx, @=<),
        op(700, xfx, @>=),
        op(700, xfx, is),
        op(700, xfx, =:=)|Ops0],
    Ops0 = [
        op(700, xfx, =\=),
        op(700, xfx, <),
        op(700, xfx, >),
        op(700, xfx, =<),
        op(700, xfx, >=),
        op(500, yfx, +),
        op(500, yfx, -),
        op(500, yfx, /\),
        op(500, yfx, \/),
        op(400, yfx, *),
        op(400, yfx, /),
        op(400, yfx, //),
        op(400, yfx, div),
        op(400, yfx, mod),
        op(400, yfx, rem),
        op(400, yfx, <<),
        op(400, yfx, >>),
        op(200, xfx, **),
        op(200, xfy, ^),
        op(200, fy, +),
        op(200, fy, -),
        op(200, fy, \),
        %% op(9,fy,fy),op(9,yf,yf),op(9,yf,yf),op(9,xfy,xfy),
        % op(9,fy,fy),op(9,yfx,yfx),
        op(9,yf,yf),op(9,fy,fy),
        % op(9,yf,yf),op(9,xfy,xfy),
        op(800, yf, '')
    ],
    Options = [
        variable_names(['X'=A]),quote(true),ops(true),
        sp(xfx,1400),operators(Ops)
    ],
    phrase(print(Options, A = -(0)), Cs),
    % phrase(print(Options, A = -(1^2)), Cs),
    % phrase(print(Options, fy(yfx(1,2))), Cs),
    % phrase(print(Options, yfx(fy(1),2)), Cs), % wrong.
    % phrase(print(Options, fy(yf(1))), Cs),
    % phrase(print(Options, yf(fy(1))), Cs), % wrong.
    % phrase(print(Options, yf(fy(yf(fy(1))))), Cs), % wrong.
    % phrase(print(Options, xfy(1,yf(2))), Cs),
    % phrase(print(Options, yf(xfy(1,2))), Cs), % wrong.
    So = user_output,
    list_map('$write_atomic'(So), Cs), nl(So).
