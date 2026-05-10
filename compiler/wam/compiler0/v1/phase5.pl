% Register allocation
phase4(Q0, s5(Live,Head,Neck,Get,Body,Dead,Proceed)) :-
    copy(Q0, s4(Live,Head,Neck,Get,Body,Dead,Proceed)),
    Is/_ = Head,
    phrase(map(constraint, Is), Cs0),
    temporary_constraints(puts, Is, Cs),
    portray_clause(user_output, constraints(Is,Cs0,Cs)),
    true.


temporary_constraints(G_2, Is, Cs) :-
    G_2s = [registers,temporaries,grounds,'$terms_uniques',list_reversed,G_2],
    list_foldl(call, G_2s, Is, Cs).

temporary_constraint(put(V)) --> '@temporary_constraint'(V, put(V)).
temporary_constraint(get(V)) --> '@temporary_constraint'(V, get(V)).

'@temporary_constraint'(x(_), E) --> [E].
'@temporary_constraint'(y(_), _) --> [].

grounds(Ts0, Ts) :-
    phrase(map(ground, Ts0), Ts).

grounds(Ts) --> map(ground, Ts).

ground(T) --> { ground(T) }, !, [T].
ground(_) --> [].


% Constraints.
puts(Ts0, Ts) :-
    phrase(map(put, Ts0), Ts).

gets(Ts0, Ts) :-
    phrase(map(get, Ts0), Ts).

puts(Ts) --> map(put, Ts).
gets(Ts) --> map(get, Ts).

put(T) --> [put(T)].
get(T) --> [get(T)].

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
