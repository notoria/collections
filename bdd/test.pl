:- include("../bagof/bagof").
:- include("bdd").
:- library("format").
:- op( 950, fx, *). *(_). goal_expansion(*_, true).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

node_count(0, S, S).
node_count(1, S, S).
node_count(if(_,D0, D1), S0, S) :-
    succ(S0, S1),
    node_count(D0, S1, S2),
    node_count(D1, S2, S).

short :-
    between(0, 4, S),
    portray_clause(user_error, S),
    formula(S, E),
    '$unique_variables'(E, Vs),
    list_equisized(Vs, Ws),
    [0|_] = Ws,
    list_chain(succ, Ws),
    findall(
        s(C,Vs),
        (   list_foldl(list_select, Vs, Ws, []),
            bdd_from_formula(E, D),
            node_count(D, 0, C)
        ),
        Es0
    ),
    list_map(term_arg0(0), Es0, Ns), \+ list_map(=(_), Ns),
    '$sort'(@<, Es0, Es),
    % [C-_|_] = Es, C >= 2^S-1,
    portray_clause(user_output, [S,E,Es]),
    false.

taut :-
    between(0, 4, S),
    formula(S, E),
    '$unique_variables'(E, Vs),
    [0|_] = Vs,
    list_chain(succ, Vs),
    bdd_from_formula(E, D),
    list_element([0,1], D),
    portray_clause(user_output, [E,D]),
    false.

'@unique'(E, D) :-
    '$unique_variables'(E, Vs),
    list_equisized(Vs, Vs0), [0|_] = Vs0, list_chain(succ, Vs0),
    list_foldl(list_select, Vs0, Vs, []),
    bdd_from_formula(E, D),
    bdd_variables(D, Ws),
    list_equisized(Vs, Ws).

unique(E, D) :-
    findall(
        D,
        '@unique'(E, D),
        % (   '$unique_variables'(E, Vs),
        %     list_equisized(Vs, Vs0), [0|_] = Vs0, list_chain(succ, Vs0),
        %     list_foldl(list_select, Vs0, Vs, []),
        %     bdd_from_formula(E, D),
        %     bdd_variables(D, Ws),
        %     list_equisized(Vs, Ws)
        % ),
        Ds
    ),
    Ds = [_|_],
    list_map(=(D), Ds).

same0 :-
    Vn = 3,
    bagof(E, (cnf(Vn, 3, E), unique(E, D)), Es),
    list_length(Es, En),
    cnf_from_bdd(D, E),
    bdd_count(D, C),
    portray_clause(user_output, [En,E,D,C]),
    false.

same :-
    Vs = [0,1,2],
    Vn = 3,
    bagof(
        E0,
        % [E0,D0,E1,D1],
        Ms0^D0^D1^E0^E1^Ws^(
            bdd_generate(Vs, D0),
            bdd_count(D0, C0),
            cnf_from_bdd(D0, E0),
            % findall(M, bdd_model(D0, M), Ms0),
            % list_sorted(@<, Ms0, Ms),
            unique(E0, D1),
            bdd_count(D1, C1),
            cnf_from_bdd(D1, E1),
            variant(E0, E1)
        ),
        Es
    ),
    list_length(Es, En),
    portray_clause(user_output, [Es,En,C0,C1]),
    false.

weird :-
    Vs = [0,1,2],
    Vn = 3,
    bdd_generate(Vs, D0),
    bdd_count(D0, C0),
    cnf_from_bdd(D0, E0),
    \+ unique(E0, _),
    findall(D, '@unique'(E0, D), Ds),
    list_map(cnf_from_bdd, Ds, Es),
    \+ list_chain(variant, Es),
    list_length(Ds, Dn),
    portray_clause(user_output, [E0,Ds,Dn,Es]),
    false.

symm :-
    Vn = 3,
    call_nth(cnf(Vn, 3, E), Nth),
    unique(E, D),
    bdd_count(D, C),
    portray_clause(user_output, [Nth,E,D,C]),
    false.

uniq :-
    Vn = 3,
    list_length(Vs, Vn),
    call_nth(cnf(Vn, 3, E), Nth),
    copy(E, F),
    '$unique_variables'(E, Vs),
    list_equisized(Vs, Vs0), [0|_] = Vs0, list_chain(succ, Vs0),
    list_foldl(list_select, Vs0, Vs, []),
    bdd_from_formula(E, D),
    bdd_variables(D, Ws),
    list_equisized(Vs, Ws),
    bdd_count(D, 1),
    % portray_clause(user_error, Count-E-D),
    portray_clause(user_output, Nth-F-D),
    false.

test :-
    false,
    call_nth(formula(S, E), Nth),
    copy(E, F),
    '$unique_variables'(E, Vs),
    list_equisized(Vs, Ws),
    [0|_] = Ws,
    list_chain(succ, Ws),
    list_foldl(list_select, Vs, Ws, []),
    bdd_from_formula(E, D),
    false.
test :-
    % false,
    between(0, 4, S),
    call_nth(formula(S, E), Nth),
    copy(E, F),
    '$unique_variables'(E, Vs),
    list_equisized(Vs, Ws),
    [0|_] = Ws,
    list_chain(succ, Ws),
    list_foldl(list_select, Vs, Ws, []),
    bdd_from_formula(E, D),
    \+ bdd(D),
    portray_clause(user_error,[S,Nth,Vs,D,F]),
    false.
test :-
    false,
    between(0, 4, S),
    % S = 5,
    formula(S, E),
    % portray_clause(user_error, E),
    % countall(label(E, _), N),
    '$unique_variables'(E, Vs),
    [0|_] = Vs,
    list_chain(succ, Vs),
    bdd_from_formula(E, D),
    % list_map(dif(D), [0,1]),
    bdd_counter(D, C0),
    bdd_count(D, C),
    % C @>= 8,
    % countall(bdd_model(D, _), N),
    % C @< N,
    dif(C0, C),
    portray_clause(user_output, [E,D,C0,C]),
    false.
