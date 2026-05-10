% More instantiation, permanent variables.

phase3(
    Q0,
    i(Live,Head,Neck,Get,Body,Dead,Proceed)
) :-
    copy(Q0, i(_,Head0,Neck,Get,Body0,Dead,Proceed)),
    Iss0 = Body0,
    p3_settings(Head0, Body0, Iss),
    list_map(registers, Iss, [Vs0|Vss0]),
    p3_cut(Get, Vs0, Vs),
    Vss = [Vs|Vss0],
    % Permanent
    list_map(permanents, Vss, Wss0),
    list_foldl(call, [list_map(list_reversed),list_reversed], Wss0, Wss),
    phrase(permanents(Wss, [], _), Yss0),
    phrase(map(map(identity), Yss0), Ys0),
    list_foldl(label_permanent, Ys0, 0, _),
    list_foldl(call, [list_map(list_reversed),list_reversed], Yss0, Yss1),
    body_permanents(Iss0, Yss1, Yss),
    % Live
    phrase(map(map(identity), Yss), Ys),
    list_length(Ys, N),
    Live = [control(allocate(N))],
    % Temporary
    phrase(map(map(temporary), Vss), Xs),
    list_map(copy(x(_)), Xs),
    % Environment trimming
    trimmer(Yss, N, Iss0),
    % Local pass
    local_pass(Yss, s(Head0,Body0), s(Head1,Body1)),
    % Void pass
    '$singles'(Xs, Ss0),
    grounds(Ss0, Xs0),
    once(list_foldl(list_select, Xs0, Ss0, Ss)),
    void_pass(Ss, s(Head1,Body1), s(Head,Body)).

p3_settings(Is0, [], [Is0]).
p3_settings(Is0, [Is1|Iss], [Is|Iss]) :-
    list_append(Is0, Is1, Is).

p3_cut([], Vs, Vs).
p3_cut([cut(get(V))], Vs, [V|Vs]).


% Permanent

body_permanents([], Yss, []) :-
    phrase(map(map(identity), Yss), []).
body_permanents([Is|Iss], Yss, Yss) :-
    list_equisized([Is|Iss], Yss).

permanents([], Ws, Ws) --> [].
permanents([Vs|Vss], Ws0, Ws) -->
    [Ys],
    { phrase(foldl(permanent(Vss), Vs, Ws0, Ws1), Ys) },
    permanents(Vss, Ws1, Ws).

permanent(_Vss, V, Ws0, Ws) -->
    { list_element(Ws0, W), W == V }, !,
    { Ws = Ws0 }.
permanent(Vss, V, Ws0, Ws) -->
    { list_element(Vss, Vs), list_element(Vs, W), W == V }, !,
    { Ws = [W|Ws0] },
    [W].
permanent(_Vss, _, Ws, Ws) --> [].

label_permanent(y(N0), N0, N) :-
    succ(N0, N).

permanents(Vs, Ys) :-
    phrase(map(permanent, Vs), Ys).

permanent(V)    --> { variable(V) }, !, [V].
permanent(y(N)) --> !, [y(N)].
permanent(_)    --> [].


% Temporary

temporaries(Is, Xs) :-
    phrase(map(temporary, Is), Xs).

temporary(V)    --> { variable(V) }, !, [V].
temporary(x(N)) --> !, [x(N)].
temporary(_)    --> [].


% Environment trimming

trimmer(_Yss, _N, []).
trimmer(Yss, N, [Is|Iss]) :-
    list_map(trim, [Is|Iss], Nss),
    list_foldl('@trimmer', Yss, s(Nss,N), s([],0)).

trim(Is, Ns) :-
    phrase(map('@trim', Is), Ns).

'@trim'(control(call(_,N))) --> !, [N].
% '@trim'(cut(down(_)))       --> !, [].
'@trim'(_)                  --> [].

'@trimmer'(Ys, s([Ns|Nss],N0), s(Nss,N)) :-
    list_length(Ys, M),
    list_map(=(N0), Ns),
    '$integer_add'(M, N, N0).


% Local pass

local_pass(Yss, s(Is0,Iss0), s(Is,Iss)) :-
    Ps0 = [],
    % Head
    phrase(foldl(local_head, Is0, Ps0, Ps1), Is),
    % Body
    list_equisized(Iss0, IsYs),
    list_map(pair_key_value, IsYs, Iss0, Yss),
    phrase(foldl(local_goal, IsYs, Ps1, _), Iss).

% local_head(Ps0, Ps) -->
%     load(head(Is0)),
%     { phrase(foldl(local_head, Is0, Ps0, Ps), Is) },
%     store(head(Is)).

local_head(I, Ps0, Ps) --> local([], I, Ps0, Ps).

% local_body(Yss, Ps0, Ps) -->
%     load(body(Iss0)),
%     { list_equisized(Iss0, IYs), list_map(pair_key_value, IYs, Iss0, Yss) },
%     { phrase(foldl(local_goal, IYs, Ps0, Ps), Iss) },
%     store(body(Iss)).

local_goal(Is0-Ys, Ps0, Ps) -->
    [Is],
    { phrase(foldl(local(Ys), Is0, Ps0, Ps1), Is) },
    { phrase(map(local_only, Ps1), Ps) }.

local_only(V-Storage) --> '@local_only'(V, V-Storage).

'@local_only'(x(_), _) --> [].
'@local_only'(y(_), E) --> [E].

local(_, I, _, _) -->
    { variable(I) }, !,
    { throw(error(instantiation_error,local//4)) }.
local(Ys, put(variable(y(N)),A), Ps0, Ps) -->
    { list_element(Ys, y(N)), list_select(y(N)-stack, Ps0, Ps1) }, !,
    { Ps = [y(N)-heap|Ps1] },
    [put(unsafe_value(y(N)),A)].
local(_, put(variable(V),A), Ps0, Ps) -->
    { list_element(Ps0, V0-_), V0 == V }, !,
    { Ps = Ps0 },
    [put(value(V),A)].
local(_, put(variable(x(N)),A), Ps0, Ps) -->
    !,
    { Ps = [x(N)-heap|Ps0] },
    [put(variable(x(N)),A)].
local(_, put(variable(y(N)),A), Ps0, Ps) -->
    !,
    { Ps = [y(N)-stack|Ps0] },
    [put(variable(y(N)),A)].
local(_, put(V,A), Ps0, Ps) -->
    { list_element([structure(_),list,constant(_)], V) }, !,
    { Ps = [A-heap|Ps0] },
    [put(V,A)].
local(_, get(variable(V),A), Ps0, Ps) -->
    { list_element(Ps0, V0-_), V0 == V }, !,
    { Ps = Ps0 },
    [get(value(V),A)].
local(_, get(variable(V),A), Ps0, Ps) -->
    !,
    { Ps = [V-reg|Ps0] },
    [get(variable(V),A)].
local(_, get(V,A), Ps0, Ps) -->
    { list_element([structure(_),list,constant(_)], V) }, !,
    { Ps = [A-heap|Ps0] },
    [get(V,A)].
local(_, set(variable(V)), Ps0, Ps) -->
    { list_element(Ps0, V0-heap), V0 == V }, !,
    { Ps = Ps0 },
    [set(value(V))].
local(_, set(variable(V)), Ps0, Ps) -->
    { list_select(V0-_, Ps0, Ps1), V0 == V }, !,
    { Ps = [V-heap|Ps1] },
    [set(local_value(V))].
local(_, set(variable(V)), Ps0, Ps) -->
    !,
    { Ps = [V-heap|Ps0] },
    [set(variable(V))].
local(_, set(constant(C)), Ps0, Ps) -->
    !,
    { Ps = Ps0 },
    [set(constant(C))].
local(_, unify(variable(V)), Ps0, Ps) -->
    { list_element(Ps0, V0-heap), V0 == V }, !,
    { Ps = Ps0 },
    [unify(value(V))].
local(_, unify(variable(V)), Ps0, Ps) -->
    { list_select(V0-_, Ps0, Ps1), V0 == V }, !,
    { Ps = [V-heap|Ps1] },
    [unify(local_value(V))].
local(_, unify(variable(V)), Ps0, Ps) -->
    !,
    { Ps = [V-heap|Ps0] },
    [unify(variable(V))].
local(_, unify(constant(C)), Ps0, Ps) -->
    !,
    { Ps = Ps0 },
    [unify(constant(C))].
local(_, control(I), Ps, Ps) -->
    !,
    [control(I)].
local(_, cut(I), Ps, Ps) -->
    !,
    [cut(I)].
local(_, I, _, _) -->
    { throw(error(domain_error(instruction,I),local//4)) }.


% Void pass

void_pass(Ss, s(Is0,Iss0), s(Is,Iss)) :-
    list_map('@void_pass'(Ss), [Is0|Iss0], [Is|Iss]).

'@void_pass'(Ss, Is0, Is) :-
    void_step(Ss, Is0, Is1),
    void_merge(Is1, Is).

void_step(Ss, Is0, Is) :-
    phrase(map(void_step(Ss), Is0), Is).

void_step(Ss, put(variable(V),A)) -->
    { list_element(Ss, W), W == V }, !,
    [put(variable(A),A)].
void_step(Ss, get(variable(V),_)) -->
    { list_element(Ss, W), W == V }, !.
void_step(Ss, set(variable(V))) -->
    { list_element(Ss, W), W == V }, !,
    [set(void(1))].
void_step(Ss, unify(variable(V))) -->
    { list_element(Ss, W), W == V }, !,
    [unify(void(1))].
void_step(_Ss, I) --> [I].

void_merge([], []).
void_merge([I0|Is0], Is) :-
    phrase(foldl(void_merge, Is0, I0, I), Is, [I]).

void_merge(set(void(N1)), set(void(N0)), I) -->
    { '$integer_add'(N0, N1, N) }, !,
    { I = set(void(N)) }.
void_merge(unify(void(N1)), unify(void(N0)), I) -->
    { '$integer_add'(N0, N1, N) }, !,
    { I = unify(void(N)) }.
void_merge(I, I0, I) --> [I0].

grounds(Ts0, Ts) :-
    phrase(map(ground, Ts0), Ts).

grounds(Ts) --> map(ground, Ts).

ground(T) --> { ground(T) }, !, [T].
ground(_) --> [].


% Registers

registers(Is, Vs) :-
    phrase(registers(Is), Vs).

registers(Is) --> map(iregisters, Is).

% Put.
iregisters(put(V,A)) --> iregisters_put(V), [A].
% Get.
iregisters(get(V,A)) --> [A], iregisters_get(V).
% Set
iregisters(set(V)) --> iregisters_set(V).
% Unify
iregisters(unify(V)) --> iregisters_unify(V).
% Control
iregisters(control(_)) --> [].
% Choice
iregisters(choice(_)) --> [].
% Indexing
iregisters(indexing(_)) --> [].
% Cut
iregisters(cut(V)) --> iregisters_cut(V).

% Put.
iregisters_put(variable(V)) --> [V].
iregisters_put(value(V)) --> [V].
iregisters_put(unsafe_value(V)) --> [V].
iregisters_put(structure(_)) --> [].
iregisters_put(list) --> [].
iregisters_put(constant(_)) --> [].
% Get.
iregisters_get(variable(V)) --> [V].
iregisters_get(value(V)) --> [V].
iregisters_get(structure(_)) --> [].
iregisters_get(list) --> [].
iregisters_get(constant(_)) --> [].
% Set
iregisters_set(variable(V)) --> [V].
iregisters_set(value(V)) --> [V].
iregisters_set(local_value(V)) --> [V].
iregisters_set(constant(_)) --> [].
iregisters_set(void(_)) --> [].
% Unify
iregisters_unify(variable(V)) --> [V].
iregisters_unify(value(V)) --> [V].
iregisters_unify(local_value(V)) --> [V].
iregisters_unify(constant(_)) --> [].
iregisters_unify(void(_)) --> [].
% Cut
iregisters_cut(block) --> [].
iregisters_cut(neck) --> [].
iregisters_cut(down(V)) --> [V].
iregisters_cut(get(V)) --> [V].
iregisters_cut(set(V)) --> [V].

