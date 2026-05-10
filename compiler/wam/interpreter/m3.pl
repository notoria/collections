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
    The M3 machine.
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
    { list_map(avlt_empty, [Rs0,Hs,Ss,Ts]), list_foldl(register, _, s(7,Rs0), s(0,Rs)) }, !,
    load(fail(false)),
    load(mode(write)),
    load(s(0)),
    load(regs(Rs)),
    load(heap(Hs)),
    load(h(0)),
    load(code(Code)),
    load(pa(PAs)),
    load(noa(0)),
    load(p(A)),
    load(cp(In)),
    load(stack(Ss)),
    load(e(0)),
    load(b(0)),
    load(hb(0)),
    load(trail(Ts)),
    load(tr(0)),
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
storage(noa(Z),   0x08, Z).
storage(p(Z),     0x09, Z).
storage(cp(Z),    0x0a, Z).
storage(stack(Z), 0x0b, Z).
storage(e(Z),     0x0c, Z).
storage(b(Z),     0x0d, Z).
storage(hb(Z),    0x0e, Z).
storage(trail(Z), 0x0f, Z).
storage(tr(Z),    0x10, Z).
size(0x11).

reset --> { size(N), term_functor(S, s/N) }, state(_, S).
load(T0) --> { storage(T0, N, T) }, state(S), { get(N, T, S, S) }.
store(T0) --> { storage(T0, N, T) }, state(S0, S), { put(N, T, S0, S) }.

storage(@(PI), PI, pa(As0), As0, pa(As), As).
storage(r(I), I, regs(Cs0), Cs0, regs(Cs), Cs).
storage(h(I), I, heap(Cs0), Cs0, heap(Cs), Cs).
storage(s(I), I, stack(Cs0), Cs0, stack(Cs), Cs).
storage(t(I), I, trail(Cs0), Cs0, trail(Cs), Cs).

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
'@execute'(choice(I)) -->
    execute_choice(I),
    load(p(P0)),
    { add(1, P0, P) },
    store(p(P)).

execute(I) -->
    { false },
    !,
    '@execute'(I),
    % { false },
    load(h(H)),
    load(s(S)),
    load(e(E)),
    load(b(B)),
    load(hb(HB)),
    load(tr(TR)),
    load(p(P)),
    load(cp(CP)),
    load(noa(NoA)),
    %
    load(regs(Rs0)),
    load(heap(Hs0)),
    load(stack(Ss0)),
    load(trail(Ts0)),
    % state(Q), { \+ ground(Q), throw(Q) },
    {   stream_property(So, alias(user_output)),
        portray_clause(So, I),
        portray_clause(So, [h-H,s-S,e-E,b-B,hb-HB,tr-TR,p-P,cp-CP,noa-NoA]),
        avlt_list(in, lr, entry, Rs0, Rs), portray_clause(So, regs(Rs)),
        avlt_list(in, lr, entry, Hs0, Hs), portray_clause(So, heap(Hs)),
        avlt_list(in, lr, entry, Ss0, Ss), portray_clause(So, stack(Ss)),
        avlt_list(in, lr, entry, Ts0, Ts), portray_clause(So, trail(Ts)),
        true
    }.
execute(I) -->
    '@execute'(I).

stop(true) --> [].
stop(false) --> executor.

executor -->
    load(fail(true)), !,
    backtrack,
    load(fail(Fail)),
    stop(Fail).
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
    store(noa(N)),
    load(@(A/N), P),
    store(p(P)).
execute_control(proceed) -->
    load(cp(CP)),
    store(p(CP)).

allocate_environment(E) -->
    allocate_stack(e, E).

deallocate_environment(E) -->
    load(b(B)),
    { '$term_compare'(R, E, B, _, _) },
    deallocate_environment_(R, E).

deallocate_environment_(>, E) -->
    deallocate_stack(e, E).
deallocate_environment_(<, _) --> [].

allocate_stack(Tag, I) -->
    load(e(E)),
    load(b(B)),
    { '$term_compare'(R, E, B, _, _) },
    allocate_stack_(Tag, I, R, E, B).

allocate_stack_(Tag, I, <, _, B) -->
    load(s(B), N),
    { list_foldl(add, [1,N,6], B, B1n6) },
    truncate_stack(B1n6),
    push(s(B1n6), Tag),
    { add(1, B1n6, I) }.
allocate_stack_(Tag, 1, =, 0, 0) -->
    push(s(0), Tag).
allocate_stack_(Tag, I, >, E, _) -->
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
    Choice instructions.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

execute_choice(try_me_else(L)) -->
    load(b(B0)),
    allocate_choice_point(B),
    load(noa(NoA)),
    push(s(B), NoA),
    { add(1, B, B1) },
    save_regs(B1, NoA),
    { add(NoA, B1, B1n0) },
    load(e(E)),
    push(s(B1n0), E),
    { add(1, B1n0, B1n1) },
    load(cp(CP)),
    push(s(B1n1), CP),
    { add(1, B1n1, B1n2) },
    push(s(B1n2), B0),
    { add(1, B1n2, B1n3) },
    load(p(P)),
    { add(L, P, Q) },
    push(s(B1n3), Q),
    { add(1, B1n3, B1n4) },
    load(tr(TR)),
    push(s(B1n4), TR),
    { add(1, B1n4, B1n5) },
    load(h(H)),
    push(s(B1n5), H),
    store(b(B)),
    store(hb(H)).
execute_choice(retry_me_else(L)) -->
    load(b(B)),
    load(s(B), NoA),
    store(noa(NoA)),
    { add(1, B, B1) },
    restore_regs(B1, NoA),
    { list_foldl(add, [NoA,3], B1, B1n3) },
    load(p(P)),
    { add(L, P, Q) },
    store(s(B1n3), Q),
    { add(1, B1n3, B1n4) },
    load(s(B1n4), TR0),
    load(tr(TR)),
    unwind_trail(TR0, TR),
    deallocate_trail(TR0),
    store(tr(TR0)),
    { add(1, B1n4, B1n5) },
    load(s(B1n5), H),
    deallocate_heap(H),
    store(h(H)),
    store(hb(H)).
execute_choice(trust_me) -->
    load(b(B)),
    load(s(B), NoA),
    store(noa(NoA)),
    { add(1, B, B1) },
    restore_regs(B1, NoA),
    { add(NoA, B1, B1n0) },
    load(s(B1n0), E),
    store(e(E)),
    { add(1, B1n0, B1n1) },
    load(s(B1n1), CP),
    store(cp(CP)),
    { add(1, B1n1, B1n2) },
    load(s(B1n2), B0),
    { add(2, B1n2, B1n4) },
    load(s(B1n4), TR0),
    load(tr(TR)),
    unwind_trail(TR0, TR),
    deallocate_trail(TR0),
    store(tr(TR0)),
    { add(1, B1n4, B1n5) },
    load(s(B1n5), H),
    deallocate_heap(H),
    store(h(H)),
    store(b(B0)),
    restore_hb(B0, HB),
    store(hb(HB)),
    deallocate_choice_point(B).

allocate_choice_point(B) -->
    allocate_stack(b, B).

deallocate_choice_point(B) -->
    deallocate_stack(b, B).

save_regs(B1, N) -->
    { '$term_compare'(R, 0, N, _, _) },
    save_regs_(B1, R, 0, N).

save_regs_(B1, <, N0, N) -->
    { add(B1, N0, B1n) },
    load(r(N0), C),
    push(s(B1n), C),
    { add(1, N0, N1) },
    { '$term_compare'(R, N1, N, _, _) },
    save_regs_(B1, R, N1, N).
save_regs_(_, =, _, _) --> [].

restore_regs(B1, N) -->
    { '$term_compare'(R, 0, N, _, _) },
    restore_regs_(B1, R, N).

restore_regs_(B1, <, N) -->
    { add(1, N0, N), add(B1, N0, B1n) },
    load(s(B1n), C),
    store(r(N0), C),
    { '$term_compare'(R, 0, N0, _, _) },
    restore_regs_(B1, R, N0).
restore_regs_(_, =, _) --> [].

unwind_trail(TR0, TR) -->
    { '$term_compare'(R, TR0, TR, _, _) },
    unwind_trail_(R, TR0, TR).

unwind_trail_(<, TR0, TR) -->
    load(t(TR0), A),
    store(A, ref(A)),
    { add(1, TR0, TR1), '$term_compare'(R, TR1, TR, _, _) },
    unwind_trail_(R, TR1, TR).
unwind_trail_(=, TR, TR) --> [].

restore_hb(B, HB) -->
    { '$term_compare'(R, 0, B, _, _) },
    restore_hb_(R, B, HB).

restore_hb_(<, B, HB) -->
    load(s(B), NoA),
    { list_foldl(add, [1,NoA,4], B, B1n4) },
    load(s(B1n4), HB).
restore_hb_(=, 0, 0) --> [].

deallocate_trail(TR0) -->
    load(tr(TR)),
    { '$term_compare'(R, TR0, TR, _, _) },
    deallocate_trail_(R, TR0, TR).

deallocate_trail_(<, TR0, _) -->
    pop(t(I), _),
    { '$term_compare'(R, TR0, I, _, _) },
    deallocate_trail_(R, TR0, I).
deallocate_trail_(=, TR0, TR0) --> [].

deallocate_heap(H0) -->
    load(h(H)),
    { '$term_compare'(R, H0, H, _, _) },
    deallocate_heap_(R, H0, H).

deallocate_heap_(<, H0, _) -->
    pop(h(I), _),
    % pop(h(_), _),
    % load(h(H)),
    { '$term_compare'(R, H0, I, _, _) },
    deallocate_heap_(R, H0, I).
deallocate_heap_(=, H0, H0) --> [].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    WAM ancillary operations.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% backtrack.
backtrack -->
    load(b(B)),
    { '$term_compare'(R, 0, B, _, _) },
    backtrack_(R, B).

backtrack_(=, 0) -->
    store(fail(true)).
backtrack_(<, B) -->
    store(fail(false)),
    load(s(B), N),
    { list_foldl(add, [1,N,3], B, B1n3) },
    load(s(B1n3), P),
    store(p(P)).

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
    store(MaxA, C),
    trail(MaxA).
bind_(ref(_), C1, A0, _) -->
    !,
    store(A0, C1),
    trail(A0).
bind_(C0, ref(_), _, A1) -->
    !,
    store(A1, C0),
    trail(A1).

register_extended(r(I), 0-r(I)).
register_extended(h(I), 1-h(I)).
register_extended(s(I), 2-s(I)).

% trail.
trail(A0) -->
    load(hb(HB0)),
    load(h(H0)),
    load(b(B0)),
    {   register_extended(A0, A),
        register_extended(h(HB0), HB),
        register_extended(h(H0), H),
        register_extended(s(B0), B)
    },
    trail_(A0, A, HB, H, B).

trail_(A0, A, HB, _, _) -->
    { '$term_compare'(<, A, HB, _, _) }, !,
    load(tr(TR0)),
    push(t(TR0), A0),
    { add(1, TR0, TR) },
    store(tr(TR)).
trail_(A0, A, _, H, B) -->
    { '$term_compare'(<, H, A, _, _), '$term_compare'(<, A, B, _, _) }, !,
    load(tr(TR0)),
    push(t(TR0), A0),
    { add(1, TR0, TR) },
    store(tr(TR)).
trail_(_, _, _, _, _) --> [].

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
test :-
    % Example 4.1, p.34
    stream_property(So, alias(user_output)),
    portray_clause(So, environment_protection),
    % Clause: `a :- b(X), c(X)`.
    Is0 = [
        control(allocate(1)),
        put(variable(y(0)),x(0)),
        control(call(b/1)),
        put(value(y(0)),x(0)),
        control(call(c/1)),
        control(deallocate)
    ],
    % Clause: `b(X) :- e(X)`.
    Is1 = [
        control(allocate(0)),
        % put(variable(x(0)),x(0)),
        control(call(e/1)),
        control(deallocate)
    ],
    % Clause: `c(1)`.
    Is2 = [
        get(structure(1/0),x(0)),
        control(proceed)
    ],
    % Clauses: `e(X) :- f(X). e(X) :- g(X)`.
    Is3 = [
        choice(try_me_else(4)),
        control(allocate(0)),
        % put(variable(x(0)),x(0)),
        control(call(f/1)),
        control(deallocate),
        choice(trust_me),
        control(allocate(0)),
        % put(variable(x(0)),x(0)),
        control(call(g/1)),
        control(deallocate)
    ],
    % Clause: `f(2)`.
    Is4 = [
        get(structure(2/0),x(0)),
        control(proceed)
    ],
    % Clause: `g(1)`.
    Is5 = [
        get(structure(1/0),x(0)),
        control(proceed)
    ],
    % Query: `?- a`.
    Is6 = [
        control(allocate(0)),
        control(call(a/0)),
        control(deallocate)
    ],
    phrase(
        machine(
            [a/0-Is0,b/1-Is1,c/1-Is2,e/1-Is3,f/1-Is4,g/1-Is5],
            Is6
        ),
        [Q0|_],
        [Q0]
    ),
    % catch(phrase(executor, [Q0|_], [Q]), Q, true),
    phrase(executor, [Q0|_], [Q]),
    % phrase(load(stack(Ss)), [Q|_], [_]), writeq(stack(Ss)), nl,
    phrase(map(load, [regs(Rs0),heap(Hs0),stack(Ss0),trail(Ts0)]), [Q|_], [_]),
    % avlt_list(in, lr, entry, Hs, Heap),
    % list_map(portray_clause(So), Heap),
        avlt_list(in, lr, entry, Rs0, Rs), portray_clause(So, regs(Rs)),
        avlt_list(in, lr, entry, Hs0, Hs), portray_clause(So, heap(Hs)),
        avlt_list(in, lr, entry, Ss0, Ss), portray_clause(So, stack(Ss)),
        avlt_list(in, lr, entry, Ts0, Ts), portray_clause(So, trail(Ts)),
    false.
test :-
    % Exercise 4.1, p.42
    stream_property(So, alias(user_output)),
    portray_clause(So, m3),
    % Clauses: `p(X, a). p(b, X). p(X, Y) :- p(X, a), p(b, Y)`.
    Is0 = [
        choice(try_me_else(4)),
        get(variable(x(2)),x(0)),
        get(structure(a/0),x(1)),
        control(proceed),
        choice(retry_me_else(4)),
        get(structure(b/0),x(0)),
        get(variable(x(2)),x(1)),
        control(proceed),
        choice(trust_me),
        control(allocate(1)),
        get(variable(x(2)),x(0)),
        get(variable(y(0)),x(1)),
        put(value(x(2)),x(0)),
        put(structure(a/0),x(1)),
        control(call(p/2)),
        put(structure(b/0),x(0)),
        put(value(y(0)),x(1)),
        control(call(p/2)),
        control(deallocate)
    ],
    % Query: `?- p(c, d)`.
    Is = [
        control(allocate(0)),
        put(structure(c/0),x(0)),
        put(structure(d/0),x(1)),
        control(call(p/2)),
        control(deallocate)
    ],
    phrase(machine([p/2-Is0], Is), [Q0|_], [Q0]),
    % catch(phrase(executor, [Q0|_], [Q]), Q, true),
    phrase(executor, [Q0|_], [Q]),
    % phrase(load(stack(Ss)), [Q|_], [_]), writeq(stack(Ss)), nl,
    phrase(map(load, [regs(Rs0),heap(Hs0),stack(Ss0),trail(Ts0)]), [Q|_], [_]),
    % avlt_list(in, lr, entry, Hs, Heap),
    % list_map(portray_clause(So), Heap),
        avlt_list(in, lr, entry, Rs0, Rs), portray_clause(So, regs(Rs)),
        avlt_list(in, lr, entry, Hs0, Hs), portray_clause(So, heap(Hs)),
        avlt_list(in, lr, entry, Ss0, Ss), portray_clause(So, stack(Ss)),
        avlt_list(in, lr, entry, Ts0, Ts), portray_clause(So, trail(Ts)),
    false.
