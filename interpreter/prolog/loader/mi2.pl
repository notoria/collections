:- include("loader").

:- library("fold").
:- library("avlt").
:- library("list").
:- library("reif").
:- library("format").


% % put(S), [S] --> [_,S].
% put(S), [S] --> [_].
% get(S), [S] --> [S].

initialize(S) :-
    avlt_empty(S0),
    list_foldl(
        call,
        [   avlt_insert(input, stream(0)),
            avlt_insert(error, stream(2)),
            avlt_insert(clauses, Cs-Cs),
            avlt_insert(predicates, S0)
        ],
        S0,
        S
    ).

finalize(_).

start :-
    initialize(S0),
    '@engine'(S0, S),
    % foldl('@engine', S0, S),
    finalize(S),
    halt(3).

engine(S0, S) :-
    read(S0, S1),
    process(S1, S2),
    engine(S2, S).

'@engine'(S0, S) :-
    avlt_search(S0, input, Si),
    '$read_term'(Si, T, _, VNs, Ss), !,
    % '$stream_get'(term(_,VNs,Ss), Si, T), !,
    list_foldl(call, [avlt_insert('$vns', VNs),avlt_insert('$ss', Ss)], S0, S1),
    term(T, S1, S2),
    '@engine'(S2, S).
'@engine'(S0, S) :-
    compile(S0, S).

term_expansion(
    (term_expansion(T0,T):-G), [(term_expansion(T0,[T|Ts0],Ts0):-G)|Ts], Ts
).
term_expansion((:-op(P,S,A)), Ts, Ts) :-
    '$op'(P, S, A).
term_expansion((:-flag(F,V)), Ts, Ts) :-
    '$flag'(P, S, A).
term_expansion((:-include(File)), Ts, Ts) :-
    '$include'(File).
    % '$path'(File, Path),
    % bb_get('$paths', Paths),
    % if_(memberd_t(Path, Paths), true, '$load_path'(Path)).

term(T, S0, S) :-
    variable(T),
    throw(error(instantiation_error,engine/2)).
term(T, S0, S) :-
    portray_clause(user_error, T),
    false.
term(T, S0, S) :-
    call_step(solve(term_expansion(T, _, _), S0, _), 2, Gs0, []),
    list_map(term_arg0(0), Gs0, Gs),
    '$valid_term_expansion'(T, Gs),
    [solve(term_expansion(T,Ts,[]),S0,S1)|_] = Gs0,
    list_foldl(term, Ts, S1, S).
term(T, S0, S) :-
    term_functor(T, (:-)/1), !,
    avlt_search(S0, error, Se),
    term_to_chars(T, [ops(true),dquote(true)], Cs, ".\n"),
    list_map(list_map(put_char(Se)), ["% Unknown directive: ",Cs]),
    S = S0.
term((?-G), S0, S) :-
    !,
    compile(S0, S1),
    query(G, S1, S).
term((H:-G), S0, S) :-
    !,
    '$valid_clause'((H:-G)),
    avlt_search(S0, clauses, Cs-[(H:-G)|Cs0]),
    avlt_insert(clauses, Cs-Cs0, S0, S).
term(T, S0, S) :-
    term_functor(T, N/A),
    N/A \= (:-)/2, !,
    term((T:-true), S0, S).

compile(S0, S) :-
    avlt_search(S0, clauses, Cs-[]),
    avlt_insert(clauses, Cs0-Cs0, S0, S1),
    list_foldl('@compile', Cs, S1, S).

'@compile'(C, S0, S) :-
    pi_clause(PI, C),
    avlt_search(S0, predicates, Ps0),
    if_(avlt_member(Ps0, PI), avlt_search(Ps0, PI, Cs0), Cs0 = []),
    list_append(Cs0, [C], Cs),
    avlt_insert(PI, Cs, Ps0, Ps),
    avlt_insert(predicates, Ps, S0, S).

query(G, S0, S) :-
    execute_cleanup(
        '@execute'(solve(G, S0, S1), Err, Succeed),
        '@post_execute'(Err, Succeed, Last)
    ),
    false.

'@execute'(G, Err, true) :-
    catch(G, Err, true).

'@post_execute'(Last, Err, false) :-
    variable(Err),
    list_map(put_char(Se), "   false.\n"),
    '$stream_flush'(Se).
'@post_execute'(Last, Err, true).

% read(S0, S) :-
%     avlt_search(S0, input, Si),
%     '$stream_get'(term(_,_,_), Si, T), !,
%     load(T, S0, S).
% read(S, S).
% 
% load(T, S0, S) :-
%     variable(T), !,
%     throw(error(instantiation_error,load/3)).
% 

load(Ds, S0, S) :-
    s(Bs,Cs0) = S0,
    list_foldl('@load', Ds, Cs0, Cs),
    S = s(Bs,Cs).

'@load'(C, Cs0, Cs) :-
    pi_clause(PI, C),
    if_(avlt_member(Cs0, PI), avlt_search(Cs0, PI, Ds0), Ds0 = []),
    list_append(Ds0, [C], Ds),
    avlt_insert(PI, Ds, Cs0, Cs).

pi_clause(N/A, (H:-_)) :-
    term_functor(H, N/A),
    atom(N).

solve(G, S0, S) :-
    s(Bs,Cs0) = S0,
    solve(Bs, G, Cs0, Cs),
    S = s(Bs,Cs).

solve(Bs, G, Cs0, Cs) :-
    variable(G), !,
    throw(error(instantiation_error,solve/4)).
solve(Bs, G, Cs0, Cs) :-
    construct(G), !,
    solve_construct(Bs, G, Cs0, Cs).
solve(Bs, G, Cs0, Cs) :-
    term_functor(G, N/A),
    '@solve'(N/A, Bs, G, Cs0, Cs).

% solve_construct(Bs, G0, Cs0, Cs) :-
%     (   term_functor(G0, call/A),
%         A @> 0
%     ->  solve_call(Bs, G0, Cs0, Cs)
%     ;   '@solve_construct'(Bs, G0, Cs0, Cs)
%     ).
solve_construct(Bs, G0, Cs0, Cs) :-
    term_functor(G0, call/A),
    A @> 0, !,
    G0 =.. [call|[G1|As0]],
    G1 =.. As1,
    list_append(As1, As0, As),
    G =.. As,
    solve(Bs, G, Cs0, Cs).
solve_construct(Bs, true, Cs, Cs) :-
    true.
solve_construct(Bs, false, Cs, Cs) :-
    false.
solve_construct(Bs, !, _, _) :-
    throw(unimplemented).
solve_construct(Bs, (G0,G1), Cs0, Cs) :-
    solve(Bs, G0, Cs0, Cs1),
    solve(Bs, G1, Cs1, Cs).
solve_construct(Bs, (G;_), Cs0, Cs) :-
    solve(Bs, G, Cs0, Cs).
solve_construct(Bs, (_;G), Cs0, Cs) :-
    solve(Bs, G, Cs0, Cs).
solve_construct(Bs, (_->_), _, _) :-
    throw(unimplemented).
solve_construct(Bs, throw(E), _, _) :-
    throw(E).
solve_construct(Bs, catch(G0, E, G1), Cs0, Cs) :-
    catch(solve(G0, Cs0, Cs), E, solve(G1, Cs0, Cs)).

'@solve'(PI, Bs, G0, Cs0, Cs) :-
    avlt_search(Bs, PI, GG), !,
    copy(GG, G0-G),
    Cs = Cs0,
    call(G).
'@solve'(PI, Bs, G0, Cs0, Cs) :-
    avlt_search(Cs0, PI, Cs1), !,
    C = (G0:-G),
    findall(C, list_element(Cs1, C), Cs2),
    Cs = Cs0,
    list_element(Cs2, C),
    solve(Bs, G, Cs0, Cs).
'@solve'(PI, Bs, G0, _, _) :-
    throw(error(existence_error(procedure,PI),solve/4)).

construct(G) :-
    term_functor(G, call/A),
    A @> 0, !.
construct(true).
construct(false).
construct(!).
construct((_,_)).
construct((_;_)).
construct((_->_)).
construct(throw(_)).
construct(catch(_,_,_)).


term_clause(T, C) :-
    variable(T),
    throw(error(instantiation_error,term_clause/2)).
term_clause(T, C) :-
    term_functor(T, (:-)/1),
    throw(error(domain_error(clause,T),term_clause/2)).
term_clause(T, C) :-
    term_functor(T, N/A),
    atom(N),
    if_(N/A=(:-)/2, C=T, C=(T:-true)).

mk_builtin(PIs, Bs) :-
    avlt_empty(Bs0),
    list_foldl(mk_builtin, PIs, Bs0, Bs).

mk_builtin(N/A, Bs0, Bs) :-
    atom(N),
    term_functor(G, N/A),
    avlt_insert(N/A, G-G, Bs0, Bs).

test :-
    avlt_empty(T0),
    list_foldl(mk_builtin, [list_length/2,succ/2], T0, Bs),
    Q0 = s(Bs,T0),
    phrase(load_from_file("source.pl"), Cs0),
    list_map(term_clause, Cs0, Cs),
    load(Cs, Q0, Q),
    solve(foldl(succ, 0, N), Q, _),
    % solve(list_length(_, N), Q, _),
    % solve(loop, Q, _),
    portray_clause(user_error, N),
    false.
