%:- include("loader").

:- library("dcg").
:- library("fold").
:- library("avlt").
:- library("list").
:- library("reif").
:- library("format").


% % put(S), [S] --> [_,S].
% put(S), [S] --> [_].
% get(S), [S] --> [S].

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tools.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

% log
log_warn(S, G, T) :-
    avlt_search(S, '$error', Se),
    '@log_warn'(G, Se, T).

log_warn(S, T) :-
    avlt_search(S, '$error', Se),
    '@log_warn'(Se, T).

'@log_warn'(G, Se, T) :-
    catch(\+ G, _, true),
    '@log_warn'(Se, T),
    false.
'@log_warn'(G, Se, T).

'@log_warn'(Se, T) :-
    '@portray_clause'(T, Cs0, []),
    list_append("% ", Cs0, Cs),
    list_map(put_char(Se), Cs),
    '$stream_flush'(Se).

log_error(S, G, T) :-
    avlt_search(S, '$error', Se),
    '@log_error'(G, Se, T).

log_error(S, T) :-
    avlt_search(S, '$error', Se),
    '@log_error'(Se, T).

'@log_error'(G, Se, T) :-
    catch(\+ G, _, true),
    '@log_warn'(Se, T),
    halt(1).
'@log_error'(G, Se, T).

'@log_error'(Se, T) :-
    '@log_warn'(Se, T),
    halt(1).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Boot.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

start :-
    initialize(S0),
    '@engine'(S0, S),
    % foldl('@engine', S0, S),
    finalize(S),
    halt(3).

initialize(S) :-
    avlt_empty(T0),
    initialize_builtin(Bs),
    initialize_goal_expansion(Cs0),
    initialize_term_expansion(Cs1),
    list_foldl(
        call,
        [   avlt_insert(goal_expansion/2, Cs0),
            avlt_insert(term_expansion/3, Cs1)
        ],
        T0,
        Ps
    ),
    list_foldl(
        call,
        [   avlt_insert('$input', stream(0)),
            avlt_insert('$error', stream(2)),
            avlt_insert('$paths', T0),
            avlt_insert('$segments', ["."]),
            avlt_insert('$clauses', Cs-Cs),
            avlt_insert('$builtins', Bs),
            avlt_insert('$predicates', Ps)
        ],
        T0,
        S
    ).

initialize_builtin(Bs) :-
    avlt_empty(Bs0),
    list_foldl(
        call,
        [   avlt_insert('$op'/3, '$op'(_A,_B,_C)-'@op'(_A,_B,_C)),
            avlt_insert('$flag'/2, '$flag'(_A,_B)-'@flag'(_A,_B)),
            % avlt_insert('$include'/1, '$include'(_A)-'@include'(_A)),
            avlt_insert('$cpfc'/1, '$cpfc'(_A)-'@cpfc'(_A)),
            avlt_insert(succ/2, succ(_A,_B)-succ(_A,_B))
        ],
        Bs0,
        Bs
    ).

initialize_goal_expansion(Cs) :-
    Cs = [].

initialize_term_expansion(Cs) :-
    Cs = [
        (term_expansion((:-op(P,S,A)), Ts, Ts) :- '$op'(P, S, A)),
        (term_expansion((:-flag(F,V)), Ts, Ts) :- '$flag'(F, V)),
        % (term_expansion((:-include(File)), Ts, Ts) :- '$include'(File)),
        (   term_expansion(
                (term_expansion(T0,T)),
                [(term_expansion(T0,[T|Ts0],Ts0):-true)|Ts],
                Ts
            ) :-
                true
        ),
        (   term_expansion(
                (term_expansion(T0,T):-G),
                [(term_expansion(T0,[T|Ts0],Ts0):-G)|Ts],
                Ts
            ) :-
                true
        )
    ].

finalize(_).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Engine.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% engine(S0, S) :-
%     read(S0, S1),
%     process(S1, S2),
%     engine(S2, S).

% '@engine'(Se, Si, Cs0, Ps0, Ps) :-
%     '$read_term'(Si, T0, _, VNs, Ss), !,
%     term(Se, Ps0, [T0], Ts),
%     list_foldl(process(Se, Si), Ts, Ps0-Cs0, Ps1-Cs),
%     '@engine'(Se, Si, Cs, Ps1, Ps).
% '@engine'(Se, Si, Cs0, Ps0, Ps) :-
%     compile(Se, Cs0, Ps0, Ps).

'@engine'(S0, S) :-
    avlt_search(S0, '$input', Si),
    '$read_term'(Si, T0, _, VNs, Ss), !,
    % '$stream_get'(term(_,VNs,Ss), Si, T0), !,
    log_error(S0, nonvariable(T0), invalid_term(T0)),
    list_foldl(call, [avlt_insert('$vns', VNs),avlt_insert('$ss', Ss)], S0, S1),
    term(T0, S1, S2),
    % conversion(T0, T), process(T, S1, S2),
    '@engine'(S2, S).
'@engine'(S0, S) :-
    compile(S0, S).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    read.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

read(mesh, S0, S) :-
    catch('$read_term'(Si, T0, _, VNs, Ss), E, '@read_error'(mesh, S0, E)), !,
    list_foldl(call, [avlt_insert('$vns', VNs),avlt_insert('$ss', Ss)], S0, S).
read(load, S0, S) :-
    catch('$read_term'(Si, T0, _, VNs, Ss), E, '@read_error'(load, S0, E)), !,
    list_foldl(call, [avlt_insert('$vns', VNs),avlt_insert('$ss', Ss)], S0, S).

'@read_error'(mesh, S0, E) :-
    false.
'@read_error'(load, S0, E) :-
    false.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Expansion.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

goal(s(S0,G0), s(S,G)) :-
    call_step(solve(goal_expansion(G0, _), S0, _), 2, Gs0, []),
    list_map(term_arg0(0), Gs0, Gs),
    '$valid_goal_expansion'(G0, Gs), !,
    [solve(goal_expansion(G0,G1),S0,S1)|_] = Gs0,
    portray_clause(user_error, goal_expansion(G0,G1)),
    goal(s(S1,G1), s(S,G)).
goal(s(S0,(G0,G1)), s(S,G)) :-
    !,
    goal(s(S0,G0), s(S1,G2)),
    goal(s(S1,G1), s( S,G3)),
    G = (G2,G3).
goal(s(S0,(G0;G1)), s(S,G)) :-
    !,
    goal(s(S0,G0), s(S1,G2)),
    goal(s(S1,G1), s( S,G3)),
    G = (G2;G3).
goal(s(S0,(G0->G1)), s(S,G)) :-
    !,
    goal(s(S0,G0), s(S1,G2)),
    goal(s(S1,G1), s( S,G3)),
    G = (G2->G3).
goal(s(S,G), s(S,G)).

term(T, _, _) :-
    variable(T),
    throw(error(instantiation_error,term/3)).
term(T, S0, _) :-
    % avlt_search(S0, '$predicates', Ps),
    % avlt_list(in, lr, value, Ps, Css),
    % portray_clause(user_error, T-Css),
    portray_clause(user_error, term(T)),
    false.
term(T, S0, S) :-
    call_step(solve(term_expansion(T, _, _), S0, _), 2, Gs0, []),
    list_map(term_arg0(0), Gs0, Gs),
    '$valid_term_expansion'(T, Gs), !,
    portray_clause(user_error, term_expansion(T)),
    [solve(term_expansion(T,Ts,[]),S0,S1)|_] = Gs0,
    list_foldl(term, Ts, S1, S).
term(T0, S0, S) :-
    conversion(T0, T),
    process(T, S0, S).

conversion(T0, T) :-
    term_functor(T0, N/A),
    % atom(N),
    PI = N/A,
    if_((PI=(?-)/1 ; PI=(:-)/1 ; PI=(:-)/2), T = T0, T = (T0:-true)).

process(T, S0, S) :-
    variable(T),
    throw(error(instantiation_error,process/3)).
process((?-G), S0, S) :-
    log_error(S0, valid((?-G)), invalid_query((?-G))),
    portray_clause(user_error, query(G)),
    compile(S0, S1),
    query(G, S1, S).
process((:-D), S0, S) :-
    directive(D, S0, S).
process((H:-G), S0, S) :-
    C = (H:-G),
    log_error(S0, valid(C), invalid_clause(C)),
    portray_clause(user_error, clause(C)),
    avlt_search(S0, '$clauses', Cs-[C|Cs0]),
    avlt_insert('$clauses', Cs-Cs0, S0, S1),
    term_functor(H, N/A),
    if_((N/A=goal_expansion/2 ; N/A=term_expansion/3), compile(S1, S), S = S1).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Compiler.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

compile(S0, S) :-
    avlt_search(S0, '$clauses', Cs-[]),
    avlt_insert('$clauses', Cs0-Cs0, S0, S1),
    % list_map(pi_clause, PIs0, Cs),
    % '$uniques'(PIs0, PIs1),
    % if_(memberd_t(goal_expansion/2, PIs1), list
    % list_foldl(list_select
    list_foldl('@compile', Cs, S1, S).

'@compile'((H:-G0), S0, S) :-
    goal(s(S0,G0), s(S1,G)),
    C = (H:-G),
    term_functor(H, N/A),
    atom(N),
    PI = N/A,
    avlt_search(S0, '$predicates', Ps0),
    if_(avlt_member(Ps0, PI), avlt_search(Ps0, PI, Cs0), Cs0 = []),
    list_append(Cs0, [C], Cs),
    avlt_insert(PI, Cs, Ps0, Ps),
    avlt_insert('$predicates', Ps, S0, S).

pi_clause(N/A, (H:-_)) :-
    term_functor(H, N/A),
    atom(N).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Directives.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

directive(D, S0, S) :-
    \+ list_element([include(_)], D), !,
    log_warn(S0, unknown_directive(D)),
    S = S0.
directive(include(File), S0, S) :-
    include(File, S0, S).

'@op'(P, S, A) :-
    '$put_operator'(P, S, A).

'@flag'(F, V) :-
    '$prolog_flag'(put, F, V).

'@include'(File) :-
    throw(unimplemented).

include(File, S0, _) :-
    \+ ground(File),
    log_error(S0, invalid_directive(include(File))).
include(File, S0, _) :-
    \+ '$list_skip_max'(_, _, File, []),
    log_error(S0, invalid_directive(include(File))).
include(File, S0, _) :-
    \+ list_map(atom, File),
    log_error(S0, invalid_directive(include(File))).
include(File, S0, _) :-
    list_element(File, C),
    \+ atom_length(C, 1),
    log_error(S0, invalid_directive(include(File))).
include(File, S0, S) :-
    avlt_search(S0, '$segments', Sgmts0),
    avlt_search(S0, '$paths', Paths0),
    avlt_search(S0, '$input', Stream0),
    path_handler(File, Path, Sgmts0, Sgmts),
    \+ avlt_search(Paths0, Path, []), !,
    % portray_clause(user_error, include(Path)),
    avlt_insert(Path, [], Paths0, Paths),
    Options = [type(text),reposition(false),eof_action(reset)],
    open_stream_from_file(Path, [read], Options, Stream),
    list_foldl(
        call,
        [avlt_insert('$paths', Paths),avlt_insert('$input', Stream)],
        S0,
        S1
    ),
    execute_cleanup('@engine'(S1, S2), close_stream(Stream, [])),
    list_foldl(
        call,
        [avlt_insert('$segments', Sgmts0),avlt_insert('$input', Stream0)],
        S2,
        S
    ).
include(File, S, S).

path_handler(Path0, _Path, _Segments0, _Segments) :-
    list_last(Path0, /), !,
    throw(error(domain_error(path,Path0),path_handler/4)).
% Absolute path case.
path_handler([/|Path0], Path, _, Segments) :-
    !,
    list_foldl(segment, Segments0, Path0, File0),
    \+ list_element(File0, /), !,
    Segments = [""|Segments0],
    file_extension(File0, File), !,
    list_append(Segments, [File], Segments1),
    phrase(join("/", Segments1), Path).
% Relative path case.
path_handler(Path0, Path, Segments0, Segments) :-
    list_foldl(segment, Segments1, Path0, File0),
    \+ list_element(File0, /), !,
    file_extension(File0, File), !,
    list_append(Segments0, Segments1, Segments),
    list_append(Segments, [File], Segments2),
    phrase(join("/", Segments2), Path).

segment(Segment, Path0, Path) :-
    list_append(Segment, [/|Path], Path0).

join(Cs0, []) --> [].
join(Cs0, [Cs|Css]) --> map(identity, Cs), map('@join'(Cs0), Css).

'@join'(Cs0, Cs) --> map(identity, Cs0), map(identity, Cs).

file_extension(File0, File) :-
    list_append(_, ".pl", File0), !,
    File = File0.
file_extension(File0, File) :-
    list_append(File0, ".pl", File).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Validation.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

valid(T) :-
    variable(T),
    throw(error(instantiation_error,valid/1)).
valid((H:-G)) :-
    valid_body(H),
    valid_body(G).
valid((?-G)) :-
    valid_body(G).


valid_body(T) :-
    variable(T),
    throw(error(instantiation_error,valid_body/1)).
valid_body((T0,T1)) :-
    !,
    valid_body(T0),
    valid_body(T1).
valid_body((T0;T1)) :-
    !,
    valid_body(T0),
    valid_body(T1).
valid_body((T0->T1)) :-
    !,
    valid_body(T0),
    valid_body(T1).
valid_body(T) :-
    term_functor(T, N/_),
    atom(N).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Query.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

query(G, S0, S) :-
    findall(0, '@query'(G, S0, _), _),
    S = S0.

'@query'(G0, S0, _) :-
    goal(s(S0,G0), s(S,G)),
    avlt_search(S, '$error', Se),
    avlt_search(S, '$vns', VNs0),
    avlt_search(S, '$input', Si),
    State = s(false,_),
    execute_cleanup(
        '@execute'(solve(G, S0, _), Err, Succeed),
        '@post_execute'(Se, Err, Succeed, Last)
    ),
    '@last_execute'(Last),
    '$terms_equations'(Err, VNs0, Terms, VNs, CNs),
    '$print_terms'(Se, Last, VNs, CNs, Terms),
    \+ '$read_key'(Si, Se, State, Last),
    !.

'@execute'(G, Err, true) :-
    catch(G, Err, true).

'@post_execute'(Se, Last, Err, true) :-
    variable(Err),
    list_map(put_char(Se), "   false.\n"),
    '$stream_flush'(Se).
'@post_execute'(Se, Last, Err, true).

'@last_execute'(false) :-
    !.
'@last_execute'(true).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Solver.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

solve(G, _, _) :-
    variable(G), !,
    throw(error(instantiation_error,solve/3)).
solve(G, S0, S) :-
    construct(G), !,
    solve_construct(G, S0, S).
% solve(G, S0, S) :-
%     special(G), !,
%     solve_special(G, S0, S).
solve(G, S0, S) :-
    term_functor(G, N/A),
    '@solve'(N/A, G, S0, S).

% solve_construct(G0, S0, S) :-
%     (   term_functor(G0, call/A),
%         A @> 0
%     ->  solve_call(G0, S0, S)
%     ;   '@solve_construct'(G0, S0, S)
%     ).
solve_construct(G0, S0, S) :-
    term_functor(G0, call/A),
    A @> 0, !,
    G0 =.. [call|[G1|As0]],
    G1 =.. As1,
    list_append(As1, As0, As),
    G =.. As,
    solve(G, S0, S).
solve_construct(true, S, S) :-
    true.
solve_construct(false, S, S) :-
    false.
solve_construct(!, _, _) :-
    throw(unimplemented).
solve_construct((G0,G1), S0, Cs) :-
    solve(G0, S0, S1),
    solve(G1, S1, S).
solve_construct((G;_), S0, S) :-
    solve(G, S0, S).
solve_construct((_;G), S0, S) :-
    solve(G, S0, S).
solve_construct((_->_), _, _) :-
    throw(unimplemented).
solve_construct(throw(E), _, _) :-
    throw(E).
solve_construct(catch(G0, E, G1), S0, S) :-
    catch(solve(G0, S0, S), E, solve(G1, S0, S)).

'@solve'(PI, G0, S0, S) :-
    avlt_search(S0, '$builtins', Bs),
    avlt_search(Bs, PI, GG), !,
    copy(GG, G0-G),
    S = S0,
    call(G).
'@solve'(PI, G0, S0, S) :-
    avlt_search(S0, '$predicates', Ps),
    avlt_search(Ps, PI, Cs0), !,
    C = (G0:-G),
    findall(C, list_element(Cs0, C), Cs),
    S = S0,
    list_element(Cs, C),
    solve(G, S0, S).
'@solve'(PI, G0, _, _) :-
    throw(error(existence_error(procedure,PI),solve/3)).

% construct(G) :-
%     (   term_functor(G, call/A),
%         A @> 0
%     ->  true
%     ;   '@construct'(G)
%     ).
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

special(put_attribute(_,_,_)).
special(put_verifier(_,_,_)).
special(put_reifier(_,_,_)).
special(get_attribute(_,_,_)).
special(get_verifier(_,_,_)).
special(get_reifier(_,_,_)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

term_clause(T, _) :-
    variable(T),
    throw(error(instantiation_error,term_clause/2)).
term_clause(T, _) :-
    term_functor(T, (?-)/1),
    throw(error(domain_error(clause,T),term_clause/2)).
term_clause(T, _) :-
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
    initialize(Q),
    % phrase(load_from_file("source.pl"), Cs0),
    % list_map(term_clause, Cs0, Cs),
    solve(foldl(succ, 0, N), Q, _),
    % solve(list_length(_, N), Q, _),
    % solve(loop, Q, _),
    portray_clause(user_error, N),
    false.
% RUST_LOG=warn =time -p ordines -t halt -l mi3 -g start

:- op(   0, xfx, -->).
:- op(   0, xfy, '|').
:- op(   0,  fx, *).
