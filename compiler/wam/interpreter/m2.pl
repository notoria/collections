:- library("avlt").
:- library("dcg").
:- library("fold").
:- library("list").
:- library("reif").
:- library("format").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Utils.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

add(X, Y, Z) :-
    '$integer_add'(X, Y, Z).

arg0(N, T, A) :-
    term_arg0(N, T, A).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    DCGs.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

% if_(Cond_1, Then__0, Else__0) -->
%     call('@if_'(Cond_1, Then__0, Else__0)).

if_(Cond_1, Then__0, Else__0, S0, S) :-
    if_(Cond_1, phrase(Then__0, S0, S), phrase(Else__0, S0, S)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    States.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].
% state(S0, S), [S] --> [S0,S].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Types.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

addr(A) :-
    \+ ground(A), !,
    throw(error(instantiation_error,addr/1)).
addr(r(I)) :-
    integer(I),
    I @>= 0.
addr(h(I)) :-
    integer(I),
    I @>= 0.
addr(s(I)) :-
    integer(I),
    I @>= 0.

cell(C) :-
    \+ ground(C), !,
    throw(error(instantiation_error,cell/1)).
cell(ref(A)) :-
    addr(A).
cell(str(I)) :-
    integer(I).
cell(A/N) :-
    atom(A),
    integer(N),
    N @>= 0.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    The M2 machine.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

machine(PCodes, QCode) -->
    reset,
    {   avlt_empty(PAs0),
        list_foldl(insert_code, PCodes, s(PAs0,c), s(PAs,Code0)),
        term_functor(Code0, N/A),
        Code0 =.. [N|Is0],
        list_append(Is0, QCode, Is),
        Code =.. [N|Is],
        list_length(Is, In)
    }, !,
    { list_map(avlt_empty, [Rs0,Hs,Ss]), list_foldl(register, _, s(7,Rs0), s(0,Rs)) }, !,
    load(fail(false)),
    load(mode(write)),
    load(s(0)),
    load(regs(Rs)),
    load(heap(Hs)),
    load(h(0)),
    load(code(Code)),
    load(pa(PAs)),
    load(p(A)),
    load(cp(In)),
    load(stack(Ss)),
    load(e(0)),
    (state(Q), { \+ ground(Q), throw(Q) } ; []).

register(_, s(N,Rs0), s(N0,Rs)) :-
    add(1, N0, N),
    avlt_insert(N0, ref(r(N0)), Rs0, Rs).

insert_code(PI-Is, s(PAs0,Code0), s(PAs,Code)) :-
    term_functor(Code0, N/A),
    Code0 =.. [N|Is1],
    list_append(Is1, Is, Is0),
    avlt_insert(PI, A, PAs0, PAs),
    Code =.. [N|Is0].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Storage.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% Tools.
get(N, T, S, S) :-
    '$term_arg0'(get, N, S, T).

put(N, T, S0, S) :-
    '$term_rst0'(N, S0, S),
    '$term_arg0'(get, N, S, T).

% Low-level.
storage(fail(Z),  0x00, Z).
storage(mode(Z),  0x01, Z).
storage(s(Z),     0x02, Z).
storage(regs(Z),  0x03, Z).
storage(heap(Z),  0x04, Z).
storage(h(Z),     0x05, Z).
storage(code(Z),  0x06, Z).
storage(pa(Z),    0x07, Z).
storage(p(Z),     0x08, Z).
storage(cp(Z),    0x09, Z).
storage(stack(Z), 0x0a, Z).
storage(e(Z),     0x0b, Z).
size(0x0c).

reset --> { size(N), term_functor(S, s/N) }, state(_, S).
load(T0) --> { storage(T0, N, T) }, state(S), { get(N, T, S, S) }.
store(T0) --> { storage(T0, N, T) }, state(S0, S), { put(N, T, S0, S) }.

storage(@(PI), PI, pa(As0), As0, pa(As), As).
storage(r(I), I, regs(Cs0), Cs0, regs(Cs), Cs).
storage(h(I), I, heap(Cs0), Cs0, heap(Cs), Cs).
storage(s(I), I, stack(Cs0), Cs0, stack(Cs), Cs).

% High-level.
push(K0, V) -->
    { storage(K0, K, P0, S0, P, S) },
    load(P0),
    {   \+ avlt_search(S0, K, _),
        avlt_insert(K, V, S0, S),
        avlt_maximum(S, K, _)
    },
    store(P).

pop(K0, V) -->
    { storage(K0, K, P0, S0, P, S) },
    load(P0),
    { avlt_remove_maximum(K, V, S0, S) },
    store(P).

load(K0, V) -->
    { storage(K0, K, P, S, _, _) },
    load(P),
    { avlt_search(S, K, V0) }, !,
    { V = V0 }.
load(A, C) -->
    { throw(error(unknown_address(A,C),load//2)) }.

store(K0, V) -->
    { storage(K0, K, P0, S0, P, S) },
    load(P0),
    { avlt_search(S0, K, _) }, !,
    { avlt_insert(K, V, S0, S) },
    store(P).
store(A, C) -->
    { throw(error(unknown_address(A,C),store//2)) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Instructions.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

'@execute'(put(V,A)) -->
    execute_put(V, A),
    load(p(P0)),
    { add(1, P0, P) },
    store(p(P)).
'@execute'(get(V,A)) -->
    execute_get(V, A),
    load(p(P0)),
    { add(1, P0, P) },
    store(p(P)).
'@execute'(set(V)) -->
    execute_set(V),
    load(p(P0)),
    { add(1, P0, P) },
    store(p(P)).
'@execute'(unify(V)) -->
    execute_unify(V),
    load(p(P0)),
    { add(1, P0, P) },
    store(p(P)).
'@execute'(control(I)) -->
    execute_control(I).

execute(I) -->
    % { false },
    !,
    '@execute'(I),
    % { false },
    load(h(H)),
    load(s(S)),
    load(e(E)),
    load(p(P)),
    load(cp(CP)),
    %
    load(regs(Rs0)),
    load(heap(Hs0)),
    load(stack(Ss0)),
    % state(Q), { \+ ground(Q), throw(Q) },
    {   stream_property(So, alias(user_output)),
        portray_clause(So, I),
        portray_clause(So, [h-H,s-S,e-E,p-P,cp-CP]),
        avlt_list(in, lr, entry, Rs0, Rs), portray_clause(So, regs(Rs)),
        avlt_list(in, lr, entry, Hs0, Hs), portray_clause(So, heap(Hs)),
        avlt_list(in, lr, entry, Ss0, Ss), portray_clause(So, stack(Ss)),
        true
    }.
execute(I) -->
    '@execute'(I).

executor -->
    fetch(I), !,
    execute(I),
    executor.
executor --> [].

fetch(I) -->
    load(p(P)),
    load(code(Code)),
    { arg0(P, Code, I) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Register address.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

register_address(x(I), r(I)) --> [].
register_address(y(I), s(Ei)) -->
    load(e(E0)),
    { list_foldl(add, [3,I], E0, Ei) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Put instructions.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

execute_put(variable(x(N)), x(I)) -->
    !,
    register_address(x(N), A),
    load(h(H0)),
    push(h(H0), ref(h(H0))),
    store(A, ref(h(H0))),
    store(r(I), ref(h(H0))),
    { add(1, H0, H) },
    store(h(H)).
execute_put(variable(y(N)), x(I)) -->
    !,
    register_address(y(N), A),
    store(A, ref(A)),
    store(r(I), ref(A)).
execute_put(value(V), x(I)) -->
    register_address(V, A),
    load(A, C),
    store(r(I), C).
execute_put(structure(PI), x(I)) -->
    load(h(H0)),
    { add(1, H0, H1) },
    push(h(H0), str(H1)),
    push(h(H1), PI),
    store(r(I), str(H1)),
    { add(1, H1, H) },
    store(h(H)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Set instructions.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

execute_set(variable(V)) -->
    register_address(V, A),
    load(h(H0)),
    push(h(H0), ref(h(H0))),
    store(A, ref(h(H0))),
    { add(1, H0, H) },
    store(h(H)).
execute_set(value(V)) -->
    register_address(V, A),
    load(h(H0)),
    load(A, C),
    push(h(H0), C),
    { add(1, H0, H) },
    store(h(H)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Get instructions.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

execute_get(variable(V), x(I)) -->
    register_address(V, A),
    load(r(I), C),
    store(A, C).
execute_get(value(V), x(I)) -->
    register_address(V, A),
    unify(A, r(I)).
execute_get(structure(PI), x(I)) -->
    deref(r(I), A),
    load(A, C),
    get_structure(PI, A, C).

get_structure(PI, A, ref(_)) -->
    !,
    load(h(H0)),
    { add(1, H0, H1) },
    push(h(H0), str(H1)),
    push(h(H1), PI),
    bind(A, h(H0)),
    { add(1, H1, H) },
    store(h(H)),
    store(mode(write)).
get_structure(PI, _, str(I)) -->
    load(h(I), PI), !,
    { add(1, I, S) },
    store(s(S)),
    store(mode(read)).
get_structure(_, _, _) -->
    store(fail(true)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Unify instructions.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

execute_unify(variable(V)) -->
    load(mode(read)), !,
    register_address(V, A),
    load(s(S0)),
    load(h(S0), C),
    store(A, C),
    { add(1, S0, S) },
    store(s(S)).
execute_unify(variable(V)) -->
    load(mode(write)), !,
    register_address(V, A),
    load(h(H0)),
    push(h(H0), ref(h(H0))),
    store(A, ref(h(H0))),
    { add(1, H0, H) },
    store(h(H)),
    load(s(S0)),
    { add(1, S0, S) },
    store(s(S)).
execute_unify(value(V)) -->
    load(mode(read)), !,
    register_address(V, A),
    load(s(S0)),
    unify(A, h(S0)),
    { add(1, S0, S) },
    store(s(S)).
execute_unify(value(V)) -->
    load(mode(write)), !,
    register_address(V, A),
    load(A, C),
    load(h(H0)),
    push(h(H0), C),
    { add(1, H0, H) },
    store(h(H)),
    load(s(S0)),
    { add(1, S0, S) },
    store(s(S)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Control instructions.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

execute_control(allocate(N)) -->
    load(e(D0)),
    allocate_environment(E0),
    push(s(E0), D0),
    { add(1, E0, E1) },
    load(cp(CP)),
    push(s(E1), CP),
    { add(1, E1, E2) },
    push(s(E2), N),
    { add(1, E2, E3) },
    store(e(E0)),
    cells(E3, N),
    load(p(P0)),
    { add(1, P0, P) },
    store(p(P)).
execute_control(deallocate) -->
    load(e(E)),
    { add(1, E, E1) },
    load(s(E1), P),
    store(p(P)),
    load(s(E), E0),
    store(e(E0)),
    deallocate_environment(E).
execute_control(call(A/N)) -->
    load(p(P0)),
    { add(1, P0, CP) },
    store(cp(CP)),
    load(@(A/N), P),
    store(p(P)).
execute_control(proceed) -->
    load(cp(CP)),
    store(p(CP)).

allocate_environment(E) -->
    allocate_stack(e, E).

deallocate_environment(E) -->
    deallocate_stack(e, E).

allocate_stack(Tag, I) -->
    load(e(E)),
    { '$term_compare'(R, E, 0, _, _) },
    allocate_stack_(Tag, I, R, E).

allocate_stack_(Tag, 1, =, 0) -->
    push(s(0), Tag).
allocate_stack_(Tag, I, >, E) -->
    { add(2, E, E2) },
    load(s(E2), N),
    { list_foldl(add, [3,N], E, E3n) },
    truncate_stack(E3n),
    push(s(E3n), Tag),
    { add(1, E3n, I) }.

truncate_stack(I0) -->
    pop(s(I), _),
    { '$term_compare'(<, I0, I, _, _) }, !,
    truncate_stack(I0).
truncate_stack(_) --> [].

cells(I, N) -->
    { '$term_compare'(R, 0, N, _, _) },
    cells_(I, R, 0, N).

cells_(I, <, N0, N) -->
    { add(I, N0, In) },
    push(s(In), ref(s(In))),
    { add(1, N0, N1), '$term_compare'(R, N1, N, _, _) },
    cells_(I, R, N1, N).
cells_(_, =, N, N) --> [].

deallocate_stack(Tag, I1) -->
    { add(1, I0, I1) },
    pop(s(I), V),
    { '$term_compare'(R, I0, I, _, _) },
    deallocate_stack_(Tag, R, I0, I, V).

deallocate_stack_(Tag, <, I0, _, _) -->
    pop(s(I), V),
    { '$term_compare'(R, I0, I, _, _) },
    deallocate_stack_(Tag, R, I0, I, V).
deallocate_stack_(_Tag, =, _I0, _I, _V) --> [].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    WAM ancillary operations.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% deref.
deref(A0, A) -->
    load(A0, ref(A1)),
    !,
    if_(A1 = A0, { A = A1 }, deref(A1, A)).
deref(A, A) --> [].

% bind.
bind(A0, A1) -->
    load(A0, C0),
    load(A1, C1),
    bind_(C0, C1, A0, A1).

bind_(ref(_), ref(_), A0, A1) -->
    !,
    {   register_extended(A0, E0),
        register_extended(A1, E1),
        '$term_compare'(_, E0, E1, _-MinA, _-MaxA)
    },
    load(MinA, C),
    store(MaxA, C).
bind_(ref(_), C1, A0, _) -->
    !,
    store(A0, C1).
bind_(C0, ref(_), _, A1) -->
    !,
    store(A1, C0).

register_extended(r(I), 0-r(I)).
register_extended(h(I), 1-h(I)).
register_extended(s(I), 2-s(I)).

% unify.
unify(A0, A1) -->
    {   avlt_empty(PDL0),
        avlt_insert(A0-A1, [], PDL0, PDL)
    },
    store(fail(false)),
    unify_(PDL), !.

unify_(PDL) -->
    { avlt_empty(PDL) }.
unify_(PDL0) -->
    { avlt_remove_minimum(A0-A1, [], PDL0, PDL) },
    deref(A0, D0),
    deref(A1, D1),
    if_(D1 = D0, unify_(PDL), unify_(PDL, D0, D1)).

unify_(PDL, D0, D1) -->
    load(D0, C0),
    load(D1, C1),
    if_(C1 = C0, unify_(PDL), unify_case_(PDL, D0, D1, C0, C1)).

unify_case_(_PDL, A0, A1, ref(A0), _) -->
    bind(A0, A1),
    !.
unify_case_(_PDL, A0, A1, _, ref(A1)) -->
    bind(A0, A1),
    !.
unify_case_(PDL0, _A0, _A1, str(I0), str(I1)) -->
    load(h(I0), PI),
    load(h(I1), PI),
    !,
    {   _/N = PI,
        add(1, I0, J0),
        add(1, I1, J1),
        list_foldl(push_, _, s(PDL0,N,J0,J1), s(PDL,0,_,_))
    },
    !,
    unify_(PDL).
unify_case_(_, _, _, _, _) -->
    store(fail(true)).

push_(_, s(T0,N0,I0,I1), s(T,N,J0,J1)) :-
    add(1, N, N0),
    avlt_insert(h(I0)-h(I1), [], T0, T),
    add(1, I0, J0),
    add(1, I1, J1).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

test :-
    false,
    % Exercice 2.1, p.13
    % Figure 2.3, p.14
    % Query: `?- p(Z, h(Z,W), f(W))`.
    stream_property(So, alias(user_output)),
    portray_clause(So, query),
    Is = [
        put(structure(h/2),x(2)),
        set(variable(x(1))),
        set(variable(x(4))),
        put(structure(f/1),x(3)),
        set(value(x(4))),
        put(structure(p/3),x(0)),
        set(value(x(1))),
        set(value(x(2))),
        set(value(x(3)))
    ],
    phrase(machine([], []), [Q0|_], [Q0]),
    phrase(map(execute, Is), [Q0|_], [Q]),
    % portray_clause(So, Q),
    % Figure 2.1, p.11
    phrase(load(heap(Hs)), [Q|_], [_]),
    avlt_list(in, lr, entry, Hs, Heap),
    list_map(portray_clause(So), Heap),
    false.
test :-
    false,
    % Exercice 2.1, p.13
    stream_property(So, alias(user_output)),
    portray_clause(So, clause),
    % Figure 2.4, p.16
    % Clause: `p(f(X), h(Y,f(a)), Y)`.
    Is = [
        get(structure(p/3),x(0)),
        unify(variable(x(1))),
        unify(variable(x(2))),
        unify(variable(x(3))),
        get(structure(f/1),x(1)),
        unify(variable(x(4))),
        get(structure(h/2),x(2)),
        unify(value(x(3))),
        unify(variable(x(5))),
        get(structure(f/1),x(5)),
        unify(variable(x(6))),
        get(structure(a/0),x(6))
    ],
    phrase(machine([], []), [Q0|_], [Q0]),
    phrase(map(execute, Is), [Q0|_], [Q]),
    % portray_clause(So, Q),
    phrase(load(heap(Hs)), [Q|_], [_]),
    avlt_list(in, lr, entry, Hs, Heap),
    list_map(portray_clause(So), Heap),
    false.
test :-
    false,
    % Exercice 2.3, 2.4, 2.5, p.19
    stream_property(So, alias(user_output)),
    portray_clause(So, mgu),
    Is = [
        put(structure(h/2),x(2)),
        set(variable(x(1))),
        set(variable(x(4))),
        put(structure(f/1),x(3)),
        set(value(x(4))),
        put(structure(p/3),x(0)),
        set(value(x(1))),
        set(value(x(2))),
        set(value(x(3))),

        get(structure(p/3),x(0)),
        unify(variable(x(1))),
        unify(variable(x(2))),
        unify(variable(x(3))),
        get(structure(f/1),x(1)),
        unify(variable(x(4))),
        get(structure(h/2),x(2)),
        unify(value(x(3))),
        unify(variable(x(5))),
        get(structure(f/1),x(5)),
        unify(variable(x(6))),
        get(structure(a/0),x(6))
    ],
    phrase(machine([], []), [Q0|_], [Q0]),
    phrase(map(execute, Is), [Q0|_], [Q]),
    % portray_clause(So, Q),
    phrase(load(heap(Hs)), [Q|_], [_]),
    avlt_list(in, lr, entry, Hs, Heap),
    list_map(portray_clause(So), Heap),
    false.
test :-
    false,
    % Exercice 2.6, 2.7, 2.8, p.23
    stream_property(So, alias(user_output)),
    portray_clause(So, m1),
    % Figure 2.10, p.24
    % Clause: `p(f(X), h(Y,f(a)), Y)`.
    Is0 = [
        get(structure(f/1),x(0)),
        unify(variable(x(3))),
        get(structure(h/2),x(1)),
        unify(variable(x(4))),
        unify(variable(x(5))),
        get(value(x(4)),x(2)),
        get(structure(f/1),x(5)),
        unify(variable(x(6))),
        get(structure(a/0),x(6)),
        control(proceed)
    ],
    % Figure 2.9, p.24
    % Query: `?- p(Z, h(Z,W), f(W))`.
    Is1 = [
        put(variable(x(3)),x(0)),
        put(structure(h/2),x(1)),
        set(value(x(3))),
        set(variable(x(4))),
        put(structure(f/1),x(2)),
        set(value(x(4))),
        control(call(p/3))
    ],
    phrase(machine([p/3-Is0], Is1), [Q0|_], [Q0]),
    catch(phrase(executor, [Q0|_], [Q]), Q, true),
    % phrase(executor, [Q0|_], [Q]),
    phrase(load(heap(Hs)), [Q|_], [_]),
    avlt_list(in, lr, entry, Hs, Heap),
    list_map(portray_clause(So), Heap),
    false.
test :-
    % Exercice 3.1, p.31
    stream_property(So, alias(user_output)),
    portray_clause(So, m2),
    % Figure 3.1, p.31
    % Clause: `p(X, Y) :- q(X, Z), r(Z, Y)`.
    Is0 = [
        control(allocate(2)),
        get(variable(x(2)),x(0)),
        get(variable(y(0)),x(1)),
        put(value(x(2)),x(0)),
        put(variable(y(1)),x(1)),
        control(call(q/2)),
        put(value(y(1)),x(0)),
        put(value(y(0)),x(1)),
        control(call(r/2)),
        control(deallocate)
    ],
    % Clause: `q(a, b)`.
    Is1 = [
        get(structure(a/0),x(0)),
        get(structure(b/0),x(1)),
        control(proceed)
    ],
    % Clause: `r(b, c)`.
    Is2 = [
        get(structure(b/0),x(0)),
        get(structure(c/0),x(1)),
        control(proceed)
    ],
    % Query: `?- p(U, V)`.
    Is3 = [
        control(allocate(0)),
        put(variable(x(0)),x(0)),
        put(variable(x(1)),x(1)),
        control(call(p/2)),
        control(deallocate)
    ],
    phrase(machine([p/2-Is0,q/2-Is1,r/2-Is2], Is3), [Q0|_], [Q0]),
    % catch(phrase(executor, [Q0|_], [Q]), Q, true),
    phrase(executor, [Q0|_], [Q]),
    % phrase(load(stack(Ss)), [Q|_], [_]), portray_clause(So, stack(Ss)),
    phrase(load(heap(Hs)), [Q|_], [_]),
    avlt_list(in, lr, entry, Hs, Heap),
    list_map(portray_clause(So), Heap),
    false.
