?- '$op'(600, xfy, :).

get_atts(V, +(Attr), As0, As) :-
    element(As0, s(V0, Attr0, _)),
    \+ \+ Attr0 = Attr,
    mi([Attr0 = Attr], As0, As),
    V == V0.
get_atts(V, -(Attr), As, As) :-
    element(As, s(V0, Attr0, _)),
    V == V0,
    \+ \+ Attr0 = Attr,
    mi([Attr0 = Attr], As, _), !,
    false.
get_atts(_, -(_), As, As).

put_atts(V, +(M:Attr), G_3, As0, [s(V, M:Attr, G_3)|As]) :-
    nonvar(M),
    atom(M),
    nonvar(Attr),
    functor(Attr, A, N),
    functor(Attr0, A, N),
    select(s(V0, M:Attr0, _), As0, As),
    V == V0.
put_atts(V, +(M:Attr), G_3, As, [s(V, M:Attr, G_3)|As]) :-
    nonvar(M),
    atom(M),
    nonvar(Attr).
% put_atts(V, -(M:Attr), _, As0, As) :-
%     nonvar(M),
%     atom(M),
%     nonvar(Attr),
%     functor(Attr, A, N),
%     functor(Attr0, A, N),
%     select(s(V0, Attr0, _), As0, As),
%     V == V0, !.
put_atts(V, -(Attr), _, As0, As) :-
    select(s(V0, Attr0, _), As0, As1),
    V == V0,
    \+ \+ Attr0 = Attr,
    mi([Attr0 = Attr], As1, As), !.
put_atts(V, -(_), _, As, As).


read_atts(+, V, D, G, As0, As) :-
    element(As0, A0),
    arg(1, A0, V0),
    V == V0,
    \+ \+ A0 = s(V, D, G), !,
    % A0 = s(V, D, G), As0 = As.
    mi([A0 = s(V, D, G)], As0, As).
read_atts(-, V, D, G, As, As) :-
    element(As, A0),
    arg(1, A0, V0),
    V == V0,
    \+ \+ A0 = s(V, D, G),
    % A0 = s(V, D, G), !,
    mi([A0 = s(V, D, G)], As, _), !,
    false.
read_atts(-, _, _, _, As, As).

write_atts(+, V, D, G_3, As0, [s(V, D, G_3)|As]) :-
    nonvar(D),
    functor(D, A, N),
    functor(D0, A, N),
    select(s(V0, D0, _), As0, As),
    V == V0, !.
write_atts(+, V, D, G_3, As, [s(V, D, G_3)|As]) :-
    nonvar(D).
% write_atts(-, V, D, _, As0, As) :-
%     nonvar(D),
%     functor(D, A, N),
%     functor(D0, A, N),
%     select(s(V0, D0, _), As0, As),
%     V == V0, !.
write_atts(-, V, D, G_3, As0, As) :-
    select(A0, As0, As1),
    arg(1, A0, V0),
    V == V0,
    \+ \+ A0 = s(V, D, G_3),
    % A0 = s(V, D, G_3), As1 = As, !.
    mi([A0 = s(V, D, G_3)], As1, As), !.
write_atts(-, _, _, _, As, As).




mi(G, As) :-
    mi([G], [], As).

mi([], As, As).
mi([G|Gs], As0, As) :-
    var(G),
    throw(error(instantiation_error, mi/3)).
% mi([G|_], As, _) :-
%     writeq([G, As]), nl, false.
mi([false|_], _, _) :- !,
    false.
mi([G0|Gs], As0, As) :-
    '$functor'(G0, call, _),
    G0 =.. [call, F|Bs], !,
    F =.. Bs0,
    append(Bs0, Bs, Zs),
    G =.. Zs,
    mi([G|Gs], As0, As).
mi([(G0, G)|Gs], As0, As) :- !,
    mi([G0, G|Gs], As0, As).
mi([(G ; _)|Gs], As0, As) :-
    G \= (_ -> _),
    mi([G|Gs], As0, As).
mi([(G0 -> G ; _)|Gs], As0, As) :-
    mi([G0], As0, As1), !,
    mi([G|Gs], As1, As).
mi([(_ ; G)|Gs], As0, As) :- !,
    mi([G|Gs], As0, As).
mi([var(V)|Gs], As0, As) :- !,
    var(V),
    mi(Gs, As0, As).
mi([nonvar(V)|Gs], As0, As) :- !,
    nonvar(V),
    mi(Gs, As0, As).
mi([A\=B|_], As, _) :-
    mi([A=B], As, _), !,
    false.
mi([_\=_|Gs], As0, As) :- !,
    mi(Gs, As0, As).
mi([read_atts(Mode, V, D, G_3)|Gs], As0, As) :- !,
    read_atts(Mode, V, D, G_3, As0, As1),
    mi(Gs, As1, As).
mi([write_atts(Mode, V, D, G_3)|Gs], As0, As) :- !,
    write_atts(Mode, V, D, G_3, As0, As1),
    mi(Gs, As1, As).
mi([G0|_], _, _) :-
    functor(G0, A, N),
    functor(G, A, N),
    \+ head_body(G, _, _),
    throw(error(existence_error(procedure, A/N), mi/3)).
mi([G0|Gs0], As0, As) :-
    copy_term(G0, G1),
    % functor(G0, A, N),
    % functor(G1, A, N),
    head_body(G1, Gs, Gs0),
    \+ \+ G0 = G1,
    unify(G0, G1, As0, As1),
    mi(Gs, As1, As).
% mi([G0|Gs0], As0, As) :-
%     head_body(G0, Gs, Gs0),
%     mi(Gs, As0, As).

unify(G, G, As0, As) :-
    map(arg(1), As0, Vs),
    term_variables(Vs, Vs), !,
    As0 = As.
unify(G0, G, As0, As) :-
    unifiable(G0, G, Us0),
    map(arg(1), As0, Vs),
    shrink(Vs, Us0, [], Us), !,
    % writeq([G0, G, Us, Vs, As0]), nl,
    attr(Us, As0, As1, Gs),
    % writeq([r, G0, G, Us, Gs, As1]), nl,
    G0 = G,
    filtered_attr(As1, As2),
    % writeq([filtered, As1, As2]), nl,
    mi(Gs, As2, As).

shrink(Vs, [], Us, Us).
shrink(Vs, [Vs0|Us0], Us1, Us) :-
    term_variables(Vs+Vs0, Vs), !,
    shrink(Vs, Us0, [Vs0|Us1], Us).
shrink(Vs, [Vs0|Us0], Us1, Us) :-
    call(Vs0),
    shrink(Vs, Us0, Us1, Us).

unifiable(X, Y, Us) :-
    unifiable_([X], [Y], [], Us).

unifiable_([], [], Us, Us).
unifiable_([X|Xs], [Y|Ys], Us0, Us) :-
    nonvar(X),
    nonvar(Y), !,
    functor(X, A, N),
    functor(Y, A, N),
    X =.. [A|Xs0],
    Y =.. [A|Ys0],
    unifiable_(Xs0, Ys0, Us0, Us1),
    unifiable_(Xs, Ys, Us1, Us).
unifiable_([X|Xs], [Y|Ys], Us0, Us) :-
    element(Us0, U0),
    element([X=Y,Y=X], U),
    U0 == U, !,
    unifiable_(Xs, Ys, Us0, Us).
unifiable_([X|Xs], [Y|Ys], Us0, Us) :-
    unifiable_(Xs, Ys, [X=Y|Us0], Us).

attr(Us, As0, As, Gs) :-
    attr_(Us, As0, As, [], Gss),
    append(Gss, Gs).

attr_([], As, As, Gss, Gss).
attr_([X=Y|Us], As0, As, Gss0, Gss) :-
    filter(ar(1, ==(X)), As0, Bs0),
    map(arg(3), Bs0, Gs0),
    next_attr(Gs0, X, Y, As0, As1, Gss0, Gss1),

    filter(ar(1, ==(Y)), As1, Bs1),
    map(arg(3), Bs1, Gs1),
    next_attr(Gs1, Y, X, As1, As2, Gss1, Gss2),

    attr_(Us, As2, As, Gss2, Gss).

next_attr([], X, Y, As, As, Gss, Gss).
next_attr([G_3|Gs0], X, Y, As0, As, Gss0, Gss) :-
    mi([call(G_3, X, Y, Gs)], As0, As1),
    next_attr(Gs0, X, Y, As1, As, [Gs|Gss0], Gss).

filtered_attr([], []).
% filtered_attr([A|As0], [A|As]) :-
%     arg(1, A, V),
%     var(V),
%     arg(2, A, D0),
%     functor(D0, A0, N0),
%     functor(D, A0, N0),
%     % \+ element(As0, s(_, D, _)), !,
%     element(As0, s(V0, D, _)),
%     V0 == V, !,
%     filtered_attr(As0, As).
filtered_attr([A|As0], As) :-
    arg(1, A, V),
    nonvar(V), !,
    filtered_attr(As0, As).
filtered_attr([A|As0], As) :-
    arg(1, A, V),
    var(V),
    arg(2, A, D),
    functor(D, A0, N0),
    functor(D0, A0, N0),
    element(As0, s(V0, D0, _)),
    V0 == V, !,
    filtered_attr(As0, As).
filtered_attr([A|As0], [A|As]) :-
    filtered_attr(As0, As).

ar(N, G_1, A0) :-
    arg(N, A0, A),
    call(G_1, A).

filter(_, [], []).
filter(G_1, [L|Ls0], Ms) :-
    call(G_1, L), !,
    Ms = [L|Ls],
    filter(G_1, Ls0, Ls).
filter(G_1, [_|Ls0], Ls) :-
    filter(G_1, Ls0, Ls).




% head_body(call(G), [G|Rs], Rs).
% head_body((G0, G), [G0, G|Rs], Rs).
% head_body((G ; _), [G|Rs], Rs).
% head_body((_ ; G), [G|Rs], Rs).
% head_body(false, [0=1|Rs], Rs).
head_body(true, Rs, Rs).
head_body(A=A, Rs, Rs).
head_body(element([A|_], A), Rs, Rs).
head_body(element([_|As], A), [element(As, A)|Rs], Rs).
head_body(map(_, []), Rs, Rs).
head_body(map(G_1, [A|As]), [call(G_1, A), map(G_1, As)|Rs], Rs).
head_body(p(_), Rs, Rs).
head_body(p(a), Rs, Rs).

head_body(freeze(V, G_0), [(
    (   var(V) ->
        write_atts(+, W, frozen(G_0), freezer),
        W = V
    ;   nonvar(V), call(G_0)
    )
)|Rs], Rs).
head_body(freezer(V, W, Gs), [(
    read_atts(+, V, frozen(G0), _),
    (   var(W) ->
        (   read_atts(+, W, frozen(G1), _) ->
            write_atts(+, V, frozen((G0, G1)), freezer)
        ;   true
        ),
        Gs = []
    ;   Gs = [G0]
    )
)|Rs], Rs).
