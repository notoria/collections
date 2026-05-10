% Register allocation
phase4(Q0, s4(Live,Head,Neck,Get,Body,Dead,Proceed)) :-
    copy(Q0, s3(Live,Head,Neck,Get,Body,Dead,Proceed)),
    p4_instr(Head, Body, Iss),
    copy(Head-Body-Iss, Head0-Body0-Iss0),
    call_nth(list_map(label_instr0, Iss), Nth),
    nl,
    portray_clause(user_output, Nth-Iss),
    p4_body(Head0, Body0, Getss),
    portray_clause(user_output, getss(Iss0,Getss)),
    call_nth(list_map(label_instr, Iss0, Getss), Nth0),
    portray_clause(user_output, Nth0/Iss0),
    ground(Iss0),
    true.

p4_body(_Head, [], [[]]).
p4_body(_Head, [Is|Iss], Getss) :-
    list_foldl(
        list_map,
        [registers,temporaries,grounds,'$uniques'],
        [Is|Iss],
        Xss
    ),
    list_map(list_equisized, Xss, Getss),
    list_map(list_map(copy(get(_))), Getss),
    list_map(list_map(term_arg0(0)), Getss, Xss).

temporary_constraints(G_2, Is, Cs) :-
    G_2s = [registers,temporaries,grounds,'$uniques',list_reversed,G_2],
    list_foldl(call, G_2s, Is, Cs).

temporary_constraint(put(V)) --> '@temporary_constraint'(V, put(V)).
temporary_constraint(get(V)) --> '@temporary_constraint'(V, get(V)).

'@temporary_constraint'(x(_), E) --> [E].
'@temporary_constraint'(y(_), _) --> [].

p4_instr(Is0, [], [Is0]).
p4_instr(Is0, [Is1|Iss], [Is|Iss]) :-
    list_append(Is0, Is1, Is).

label_instr0(Is) :-
    ground(Is), !.
label_instr0(Is) :-
    list_foldl(call, [registers,temporaries,grounds], Is, [W|Ws]),
    list_foldl(p4_max, Ws, W, x(M0)),
    phrase(map(constraint, Is), Cs0),
    phrase(map(temporary_constraint, Cs0), Cs1),
    list_foldl(list_map, [term_arg0(0),term_arg0(0)], Cs1, Ns0),
    succ(M0, M), p4_allocate(M, Ns0),
    % list_chain(succ, [M0|Vs0]), portray_clause(user_output, Is-Is0),
    true.

p4_max(M, S0, S) :-
    '$term_compare'(_, M, S0, _, S).

p4_allocate(_M0, []).
p4_allocate(M0, [V|Vs]) :-
    variable(V), !,
    p4_nat(M0, M),
    list_map(\==(M), Vs),
    V = M, !,
    p4_allocate(M0, Vs).
p4_allocate(M0, [_|Vs]) :-
    p4_allocate(M0, Vs).

p4_nat(N, N).
p4_nat(N0, N) :-
    succ(N0, N1),
    p4_nat(N1, N).

label_instr(Is, _Gets) :-
    ground(Is), !.
label_instr(Is, Gets) :-
    phrase(map(constraint, Is), Cs0),
    phrase(map(temporary_constraint, Cs0), Cs1),
    list_append(Cs1, Gets, Cs),
    portray_clause(user_output, c(Cs)),
    label_constraint(Cs).

label_constraint([]).
label_constraint([C0|Cs0]) :-
    ground(C0), !,
    label_constraint(Cs0).
label_constraint([get(_)|_]) :-
    throw(error(unexpected,_)).
label_constraint([put(X)|Cs0]) :-
    grounds(Cs0, Cs1),
    list_foldl(list_map, [term_arg0(0),term_arg0(0)], Cs1, Ns0),
    list_foldl(p4_max, Ns0, 0, M0), succ(M0, M),
    between(0, M, N),
    phrase(p4_get(X, x(N)), Cs0),
    X = x(N),
    label_constraint(Cs0).

p4_get(_X0, _X1) --> [].
p4_get(X0, X1) -->
    map(identity, _), [put(X2)], { X2 == X1 },
    map(identity, _), [get(X3)], { X3 == X0 }, !,
    { false }.
p4_get(_X0, X1) -->
    map(identity, Cs), [get(X2)],
    { X1 == X2 }, !,
    { list_element(Cs, put(X3)), X3 == X1 }, !,
    map(identity, _).
p4_get(_X0, X1) -->
    map(identity, Cs),
    { list_map(\==(get(X1)), Cs) }.


% Constraints.
puts(Ts0, Ts) :-
    phrase(map(put, Ts0), Ts).

gets(Ts0, Ts) :-
    phrase(map(get, Ts0), Ts).

puts(Ts) --> map(put, Ts).
gets(Ts) --> map(get, Ts).

put(put(T)) --> [put(T)].
put(get(_)) --> [].

get(put(_)) --> [].
get(get(T)) --> [get(T)].

% Put.
constraint(put(V,A)) --> constraint_put(V), [put(A)].
% Get.
constraint(get(V,A)) --> [get(A)], constraint_get(V).
% Set
constraint(set(V)) --> constraint_set(V).
% Unify
constraint(unify(V)) --> constraint_unify(V).
% Control
constraint(control(_)) --> [].
% Choice
constraint(choice(_)) --> [].
% Indexing
constraint(indexing(_)) --> [].
% Cut
constraint(cut(V)) --> constraint_cut(V).

% Put.
constraint_put(variable(V)) --> [put(V)].
constraint_put(value(V)) --> [get(V)].
constraint_put(unsafe_value(V)) --> [get(V)].
constraint_put(structure(_)) --> [].
constraint_put(list) --> [].
constraint_put(constant(_)) --> [].
% Get.
constraint_get(variable(V)) --> [put(V)].
constraint_get(value(V)) --> [get(V)].
constraint_get(structure(_)) --> [].
constraint_get(list) --> [].
constraint_get(constant(_)) --> [].
% Set
constraint_set(variable(V)) --> [put(V)].
constraint_set(value(V)) --> [get(V)].
constraint_set(local_value(V)) --> [get(V)].
constraint_set(constant(_)) --> [].
constraint_set(void(_)) --> [].
% Unify
constraint_unify(variable(V)) --> [put(V)].
constraint_unify(value(V)) --> [get(V)].
constraint_unify(local_value(V)) --> [get(V)].
constraint_unify(constant(_)) --> [].
constraint_unify(void(_)) --> [].
% Cut
constraint_cut(block) --> [].
constraint_cut(neck) --> [].
constraint_cut(cut(V)) --> [get(V)].
constraint_cut(get(V)) --> [put(V)].
constraint_cut(set(V)) --> [get(V)].
