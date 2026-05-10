% Source: https://sicstus.sics.se/sicstus/docs/3.7.1/html/sicstus_17.html
% Source: https://sicstus.sics.se/sicstus/docs/latest4/html/sicstus.html/lib_002datts.html#lib_002datts

% Compile attributed variable like `dcgs`.

get_atts(S, _, _, _, _, _) :-
    '$variable'(S),
    throw(error(instantiation_error,get_atts/3)).
get_atts(_, V, _, _, _, _) :-
    '$nonvariable'(V),
    throw(error(uninstantiation_error,get_atts/3)).
get_atts(+, V, D, G_3, As0, As) :-
    element(As0, A0),
    arg(1, A0, V0),
    V == V0,
    \+ \+ A0 = s(V,D,G_3), !,
    % A0 = s(V,D,G_3), As0 = As.
    mi([A0 = s(V,D,G_3)], As0, As).
get_atts(-, V, D, G_3, As, As) :-
    element(As, A0),
    arg(1, A0, V0),
    V == V0,
    \+ \+ A0 = s(V,D,G_3),
    % A0 = s(V,D,G_3), !,
    mi([A0 = s(V,D,G_3)], As, _), !,
    false.
% get_atts(-, V, D, G_3, As, As) :-
%     '$nonvariable'(D),
%     functor(D, A, N),
%     functor(D0, A, N),
%     element(As, A0),
%     arg(1, A0, V0),
%     V == V0,
%     \+ \+ A0 = s(V,D,G_3), !,
%     % A0 = s(V,D,G_3), !,
%     % mi([A0 = s(V,D,G_3)], As, _), !,
%     false.
get_atts(-, _, _, _, As, As).

put_atts(S, _, _, _, _, _) :-
    '$variable'(S),
    throw(error(instantiation_error,put_atts/3)).
put_atts(_, V, _, _, _, _) :-
    '$nonvariable'(V),
    throw(error(uninstantiation_error,put_atts/3)).
put_atts(_, _, D, _, _, _) :-
    '$variable'(D),
    throw(error(instantiation_error,put_atts/3)).
put_atts(+, V, D, G_3, As0, [s(V,D,G_3)|As]) :-
    functor(D, A, N),
    functor(D0, A, N),
    select(s(V0,D0,_), As0, As),
    V == V0, !.
put_atts(+, V, D, G_3, As, [s(V,D,G_3)|As]).
% put_atts(-, V, D, _, As0, As) :-
%     functor(D, A, N),
%     functor(D0, A, N),
%     select(s(V0,D0,_), As0, As),
%     V == V0, !.
put_atts(-, V, D, G_3, As0, As) :-
    select(A0, As0, As1),
    arg(1, A0, V0),
    V == V0,
    \+ \+ A0 = s(V,D,G_3),
    % A0 = s(V,D,G_3), As1 = As, !.
    mi([A0 = s(V,D,G_3)], As1, As), !.
put_atts(-, _, _, _, As, As).




mi(G, As) :-
    mi([G], [], As).

mi([], As, As).
mi([G|_], _, _) :-
    '$variable'(G),
    throw(error(instantiation_error,mi/3)).
mi([G|_], As, _) :-
    false,
    writeq([G,As]), nl,
    false.
mi([false|_], _, _) :-
    !,
    false.
mi([true|Gs], As0, As) :-
    !,
    mi(Gs, As0, As).
mi([G0|Gs], As0, As) :-
    '$functor'(G0, call, N),
    N @> 0,
    G0 =.. [call,F|Bs0], !,
    F =.. Bs1,
    append(Bs1, Bs0, Bs),
    G =.. Bs,
    mi([G|Gs], As0, As).
mi([(G0, G)|Gs], As0, As) :-
    !,
    mi([G0,G|Gs], As0, As).
mi([(G ; _)|Gs], As0, As) :-
    G \= (_->_),
    mi([G|Gs], As0, As).
mi([(G0 -> G ; _)|Gs], As0, As) :-
    mi([G0], As0, As1), !,
    mi([G|Gs], As1, As).
mi([(_ ; G)|Gs], As0, As) :-
    !,
    mi([G|Gs], As0, As).
mi([(G0 -> G)|Gs], As0, As) :-
    mi([G0], As0, As1), !,
    mi([G|Gs], As1, As).
% mi([!|Gs], As0, As) :-
%     mi(Gs, As0, As).
% mi([!|_], _, _) :-
%     throw(cut).
mi([catch(G0, E, G)|Gs], As0, As) :-
    catch(mi([G0|Gs], As0, As), E, mi([G|Gs], As0, As)).
mi([throw(E)|Gs], As0, As) :-
    throw(E).
mi([A \= B|_], As, _) :-
    mi([A = B], As, _), !,
    false.
mi([_ \= _|Gs], As0, As) :-
    !,
    mi(Gs, As0, As).
mi([get_atts(Mode, V, D, G_3)|Gs], As0, As) :-
    !,
    get_atts(Mode, V, D, G_3, As0, As1),
    mi(Gs, As1, As).
mi([put_atts(Mode, V, D, G_3)|Gs], As0, As) :-
    !,
    put_atts(Mode, V, D, G_3, As0, As1),
    mi(Gs, As1, As).
% mi([G0|_], _, _) :-
%     functor(G0, A, N),
%     \+ pi(A, N), !,
%     throw(error(existence_error(procedure,A/N),mi/3)).
mi([G0|Gs0], As0, As) :-
    copy_term(G0, G),
    head_body(G, Gs, Gs0),
    unify(G0, G, As0, As1),
    mi(Gs, As1, As).
    % catch(mi(Gs, As1, As), cut, false).

unify(G0, G, As0, As) :-
    map(arg(1), As0, Vs0),
    '$sort'(@<, Vs0, Vs),
    unify_(G0, G, Vs, As0, As).

unify_(G, G, Vs, As0, As) :-
    all('$variable', Vs),
    term_variables(Vs, Vs), !,
    As0 = As.
unify_(G0, G, Vs, As0, As) :-
    unifiable(G0, G, Eqs0),
    shrink(Vs, Eqs0, Eqs),
    % writeq([G0, G, Eqs, Vs, As0]), nl,
    attr(Eqs, As0, As1, Gs),
    % writeq([r, G0, G, Eqs, Gs, As1]), nl,
    G0 = G,
    filter_attrs(As1, As2),
    % writeq([filtered, As1, As2]), nl,
    mi(Gs, As2, As).

shrink(_, [], []).
shrink(Vs, [Eq|Eqs0], Eqs) :-
    call(Eq),
    all('$variable', Vs),
    term_variables(Vs, Vs), !,
    shrink(Vs, Eqs0, Eqs).
shrink(Vs, [Eq|Eqs0], [Eq|Eqs]) :-
    shrink(Vs, Eqs0, Eqs).

unifiable(X, Y, Eqs) :-
    \+ \+ X = Y,
    unifiable_([X], [Y], Eqs, Eqs, []).

unifiable_([], [], _, Eqs, Eqs).
unifiable_([X|Xs], [Y|Ys], Eqs0, Eqs1, Eqs) :-
    '$nonvariable'(X),
    '$nonvariable'(Y), !,
    functor(X, A, N),
    functor(Y, A, N),
    X =.. [A|Xs0],
    Y =.. [A|Ys0],
    unifiable_(Xs0, Ys0, Eqs0, Eqs1, Eqs2),
    unifiable_(Xs, Ys, Eqs0, Eqs2, Eqs).
unifiable_([X|Xs], [Y|Ys], Eqs0, Eqs1, Eqs) :-
    element([X=Y,Y=X], Eq),
    \+ all(\==(Eq), Eqs0), !,
    unifiable_(Xs, Ys, Eqs0, Eqs1, Eqs).
unifiable_([X|Xs], [Y|Ys], Eqs0, [X=Y|Eqs1], Eqs) :-
    unifiable_(Xs, Ys, Eqs0, Eqs1, Eqs).

attr(Eqs, As0, As, Gs) :-
    attr_(Eqs, As0, As, Gss, []),
    append(Gss, Gs).

attr_([], As, As, Gss, Gss).
attr_([X=Y|Eqs], As0, As, Gss0, Gss) :-
    % TODO: Investigate `==(X)` and `==(Y)`, since goals are executed.
    filter(ar(1, ==(X)), As0, SubAs0),
    map(arg(3), SubAs0, Gs0),
    next_attr(Gs0, X, Y, As0, As1, Gss0, Gss1),

    filter(ar(1, ==(Y)), As1, SubAs1),
    map(arg(3), SubAs1, Gs1),
    next_attr(Gs1, Y, X, As1, As2, Gss1, Gss2),

    attr_(Eqs, As2, As, Gss2, Gss).

next_attr([], X, Y, As, As, Gss, Gss).
next_attr([G_3|Gs], X, Y, As0, As, [Gs0|Gss0], Gss) :-
    mi([call(G_3, X, Y, Gs0)], As0, As1),
    next_attr(Gs, X, Y, As1, As, Gss0, Gss).

filter_attrs([], []).
% filter_attrs([A|As0], [A|As]) :-
%     arg(1, A, V),
%     '$variable'(V),
%     arg(2, A, D0),
%     functor(D0, A0, N0),
%     functor(D, A0, N0),
%     % \+ element(As0, s(_, D, _)), !,
%     element(As0, s(V0, D, _)),
%     V0 == V, !,
%     filter_attrs(As0, As).
filter_attrs([A|As0], As) :-
    arg(1, A, V),
    '$nonvariable'(V), !,
    filter_attrs(As0, As).
filter_attrs([A|As0], As) :-
    arg(1, A, V),
    '$variable'(V),
    arg(2, A, D),
    functor(D, A0, N0),
    functor(D0, A0, N0),
    element(As0, s(V0, D0, _)),
    V0 == V, !,
    filter_attrs(As0, As).
filter_attrs([A|As0], [A|As]) :-
    filter_attrs(As0, As).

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
head_body(select(A0, [A0|As], As), Rs, Rs).
head_body(select(A0, [A|As0], [A|As]), [select(A0, As0, As)|Rs], Rs).
head_body(map(_, []), Rs, Rs).
head_body(map(G_1, [A|As]), [call(G_1, A), map(G_1, As)|Rs], Rs).
head_body(p(_), Rs, Rs).
head_body(p(a), Rs, Rs).

head_body(variable(T), Rs, Rs) :-
    '$variable'(T).
head_body('$nonvariable'(T), Rs, Rs) :-
    '$nonvariable'(T).
head_body(T0==T, Rs, Rs) :-
    T0 == T.
head_body(T0\==T, Rs, Rs) :-
    T0 \== T.
head_body(sort(As0,As), Rs, Rs) :-
    sort(As0, As).

head_body(freeze(V, G_0), [(
    (   variable(V) ->
        put_atts(+, W, frozen(G_0), freezer),
        W = V
    ;   '$nonvariable'(V), call(G_0)
    )
)|Rs], Rs).
head_body(freezer(V, W, Gs), [(
    get_atts(+, V, frozen(G0), _),
    (   variable(W) ->
        (   get_atts(+, W, frozen(G1), _) ->
            put_atts(+, V, frozen((G0, G1)), freezer)
        ;   true
        ),
        Gs = []
    ;   Gs = [G0]
    )
)|Rs], Rs).

head_body(domain(V, Dom0), [(
    (   variable(Dom0) ->
        get_atts(+, V, dom(Dom0), _)
    ;   map('$nonvariable', Dom0),
        sort(Dom0, Dom),
        Dom = [E|Es],
        (   Es = [] ->
            V = E
        ;   put_atts(+, W, dom(Dom), contraction),
            V = W
        )
    )
)|Rs], Rs).
head_body(contraction(V, W, Gs), [(
    get_atts(+, V, dom(Dom0), _),
    (   variable(W) ->
        (   get_atts(+, W, dom(Dom1), _) ->
            intersection(Dom0, Dom1, Dom),
            Dom = [E|Es],
            (   Es = [] ->
                Gs = [W=E]
            ;   put_atts(+, V, dom(Dom), contraction),
                % put_atts(+, W, dom(Dom), contraction),
                Gs = []
            )
        ;   Gs = []
        )
    ;   (   element(Dom0, W) ->
            true
        ;   false
        ),
        Gs = []
    )
)|Rs], Rs).
head_body(intersection(Us, Vs, Ws), [(
    (   (Us = [] ; Vs = []) ->
        Ws = []
    ;   [U|Us0] = Us,
        (   select(V, Vs, Vs0), U == V ->
            [U|Ws0] = Ws
        ;   Vs0 = Vs,
            Ws0 = Ws
        ),
        intersection(Us0, Vs0, Ws0)
    )
)|Rs], Rs).

/*
head_body(dif(X, Y), [(
    X \== Y,
    (   X \= Y ->
        true
    ;   put
    )
)|Rs], Rs).
head_body(differentiator(V, W, Gs), [(
    get_atts(+, V, dif(Vs), _),
    (   variable(W) ->
        (   get_atts(+, W, dif(Ws), _) ->
            intersection(Vs, Ws, Xs),
            map(differentiate(V, W), Xs, Gs)
        ;   Gs = []
        )
    ;   Gs = []
    )
)|Rs], Rs).
% */


/*
dif(X, Y) :-
    X \== Y,
    dif_(X, Y).

dif_(X, Y) :-
    X \= Y, !.
dif_(X, Y) :-
    throw(error(instantiation_error,dif/2)).
%*/

