:- library("dcg").
:- library("list").
:- include("loader").

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tools.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- op(950, fx, *). *(_). goal_expansion(*_, true).

identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

map(_G__2, [], []) --> [].
map(G__2, [E0|Es0], [E|Es]) --> call(G__2, E0, E), map(G__2, Es0, Es).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Meta.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

xref(Path, Metas, Graph) :-
    phrase(load_from_file(Path), Clauses),
    Metas0 = [
        call(0),
        call(1,?),
        call(2,?,?),
        call(3,?,?,?),
        call(4,?,?,?,?),
        call(5,?,?,?,?,?),
        call(6,?,?,?,?,?,?),
        call(7,?,?,?,?,?,?,?),
        (0,0),
        (0;0),
        (0->0),
        once(0),
        \+0,
        catch(0,?,0),
        execute_cleanup(0,0),
        call_nth(0,?),
        findall(?,0,?),
        findall(?,0,?,?)
    ],
    findall(
        N/A,
        (   list_element(Clauses, Clause),
            clause_head(Clause, Head),
            '$term_functor'(Head, N, A)
        ),
        PIs0
    ),
    '$uniques'(PIs0, PIs),
    portray_clause(user_error, PIs),
    list_map(pi_term, PIs, Fs),
    list_append(Metas0, Fs, Metas),
    meta_inferencer(Metas, Clauses),
    term_variables(Metas, Vs),
    list_map(=(?), Vs),
    portray_clause(user_error, Metas).

clause_head(T, _) :-
    variable(T), !,
    throw(error(instantiation_error,clause_head/2)).
clause_head((H:-D), T) :-
    !, T = H.
clause_head(T, T).

pi_term(N/A, T) :-
    '$term_functor'(T, N, A).

meta_inferencer(Ms, Cs) :-
    copy(Ms, Ns),
    list_map(meta_walker(Ms), Cs),
    \+ variant(Ms, Ns), !,
    meta_inferencer(Ms, Cs).
meta_inferencer(_, _).

meta_walker(Ms, (H0:-B0)) :-
    % portray_clause(user_error, clause(H0)),
    copy((H0:-B0), (H1:-G)),
    remake_head(H1, H),
    '$term_functor'(H, N, A),
    '$term_functor'(M, N, A),
    once(list_element(Ms, M)),
    phrase(meta_walk(Ms, G), Eqs),
    % portray_clause(user_error, eqs(G-Eqs)),
    list_map(call, Eqs),
    % portray_clause(user_error, meta(M)),
    \+ subsumes(H, M),
    M = H.
meta_walker(_, _).

remake_head(H0, H) :-
    H0 =.. [N|As0],
    phrase(map(variable_only, As0), As),
    H =.. [N|As].

variable_only(T) -->
    { variable(T) }, !,
    [T].
variable_only(_) --> [_].

meta_walk(Ms, G) -->
    {   '$term_functor'(G, N, A),
        '$term_functor'(M, N, A),
        once(list_element(Ms, M)),
        G =.. [N|Ts],
        M =.. [N|Ns],
        phrase(map(zero_walk, Ns, Ts), Gs)
    }, !,
    % { portray_clause(user_error, goals(G-Gs)) },
    map(key_variable, Ns, Ts),
    map(meta_walk(Ms), Gs).
meta_walk(_, _) --> [].

zero_walk(N, T) -->
    { N == 0, nonvariable(T) }, !,
    [T].
zero_walk(_, _) --> [].

key_variable(N, T) -->
    { nonvariable(N), integer(N), variable(T) }, !,
    [N=T].
key_variable(_, _) --> [].

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- library("format").

test :-
    % xref("./list.pl", Metas, Graph),
    xref("./small.pl", Metas, Graph),
    false.
