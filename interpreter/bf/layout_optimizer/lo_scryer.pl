:- use_module(library(debug)).
:- use_module(library(reif)).
:- use_module(library(dif)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).
:- use_module(library(pairs)).


list_without_([], _, []).
list_without_([L0|Ls0], L, Ls) :-
    if_(L0 = L,
        list_without_(Ls0, L, Ls),
        (   Ls = [L0|Ls1],
            list_without_(Ls0, L, Ls1)
        )
    ).

integer(I, true) :-
    integer(I), !.
integer(I, false) :-
    \+ integer(I), !.

var(V, true) :-
    var(V), !.
var(V, false) :-
    nonvar(V), !.

move([], N, [N]).
move([I|Is0], N, [N|Is]) :-
    \+ member(I, "<>"), !,
    normal([I|Is0], Is).
move([>|Is0], N0, Ns) :-
    N1 is N0 + 1, !,
    move(Is0, N1, Ns).
move([<|Is0], N0, Ns) :-
    N1 is N0 - 1, !,
    move(Is0, N1, Ns).

normal([], []).
normal([I|Is0], [I|Is]) :-
    \+ member(I, "<>"), !,
    normal(Is0, Is).
normal([I|Is0], Is) :-
    member(I, "<>"), !,
    move([I|Is0], 0, Is).

int([], []).
int([I|Is0], [I|Is]) :-
    integer(I), !,
    int(Is0, Is).
int([_|Is0], Is) :-
    int(Is0, Is).

motion_addr([I|Is0], Is) :-
    motion_addr_(Is0, I, Is).

motion_addr_([], H, [H]).
motion_addr_([I1|Is0], I0, [I0|Is]) :-
    I is I0 + I1,
    motion_addr_(Is0, I, Is).


layout([], []).
layout([L|Ls], Ms) :-
    layout_(Ls, L, Ms).

layout_([], _, []).
layout_([L1|Ls], L0, Ms) :-
    D0 is L1 - L0,
    lcompare(D0, O, D),
    length(Ms0, D),
    maplist(=(O), Ms0),
    append(Ms0, Ms1, Ms),
    layout_(Ls, L1, Ms1).

lcompare(D0, O, D) :-
    compare(O, D0, 0),
    lcompare_(O, D0, D).

lcompare_(<, D0, D) :-
    D is -D0.
lcompare_(=, D, D).
lcompare_(>, D, D).

% optimize_layout(Ls).

:- use_module(library(clpz)).

sum([L|Ls], S) :-
    sum_(Ls, L, S).

sum_([], S, S).
sum_([L|Ls], S0, S) :-
    S1 #= S0 + L,
    sum_(Ls, S1, S).

dsum([L|Ls], S) :-
    dsum_(Ls, L, S).

dsum_([], _, 0).
dsum_([L1|Ls], L0, S) :-
    S #= abs(L1 - L0) + S0,
    dsum_(Ls, L1, S0).

addr_old_new(As0, As) :-
    addr_old_new_(As0, [], RevAAs),
    reverse(RevAAs, AAs),
    pairs_keys_values(AAs, As0, As).

addr_old_new_([], AAs, AAs).
addr_old_new_([A0|As0], AAs1, AAs) :-
    member(A0-A, AAs1), !,
    addr_old_new_(As0, [A0-A|AAs1], AAs).
addr_old_new_([A0|As0], AAs1, AAs) :-
    \+ member(A0-_, AAs1), !,
    addr_old_new_(As0, [A0-_|AAs1], AAs).

addr_motion([A|As], Ms) :-
    addr_motion_(As, A, Ms).

addr_motion_([], _, []).
addr_motion_([A1|As], A0, [M|Ms]) :-
    M is A1 - A0,
    addr_motion_(As, A1, Ms).

replace(_, [], []).
replace(As, [I|Is0], [I|Is]) :-
    \+ integer(I), !,
    replace(As, Is0, Is).
replace([A|As], [I0|Is0], Is) :-
    integer(I0), !,
    I #= abs(A),
    compare(O, A, 0),
    length(Is1, I),
    maplist(=(O), Is1),
    append(Is1, Is2, Is),
    replace(As, Is0, Is2).

% /*
split0([], []) --> [].
split0([[I|Is]|Iss], Ms) --> seq([I|Is]),
    { maplist(atom, [I|Is]) },
    split0(Iss, Ms).
split0([_|Iss], [M|Ms]) --> [M],
    { integer(M) },
    split0(Iss, Ms).

split1([], []) --> [].
split1(Iss, Ms) --> split1a(Iss, Ms).
split1(Iss, Ms) --> split1n(Iss, Ms).

split1a([], []) --> [].
split1a([Is|Iss], Ms) --> seq(Is),
    { [_|_] = Is, maplist(atom, Is) },
    split1n(Iss, Ms).

split1n([], []) --> [].
split1n([_|Iss], [M|Ms]) --> [M],
    { integer(M) },
    split1a(Iss, Ms).

split([], []) --> [].
split([_|Is], [M|Ms]) -->
    [M],
    { (var(M); integer(M)) },
    split(Is, Ms).
split([I|Is], Ms) -->
    [I],
    { atom(I) },
    split(Is, Ms).
% */

instr([], [], [], [], 0).
instr(Is0, Is, As, Ms, D) :-
    normal(Is0, Is1),
    % Remove useless motion.
    list_without_(Is1, 0, [I2|Is2]),
    % Remove initial shift.
    if_(integer(I2), Is3 = [0|Is2], Is3 = [0, I2|Is2]),
    % Extract motions.
    int(Is3, Ms0),
    % Compute addresses.
    motion_addr(Ms0, As0),

    addr_old_new(As0, As),

    term_variables(As, Vs),
    all_distinct(Vs),
    length(Vs, B),
    MinusB is -B,
    Vs ins MinusB..B,
    dsum(As, D),
    sum(As, S),
    S #>= 0,
    [0|_] = As,
    labeling([min], [D]),
    label(Vs),

    addr_motion(As, Ms1),
    Ms = [0|Ms1],
    replace(Ms, Is3, Is).

% Vs = [_, A, _, _, A], term_variables(Vs, Vs0), all_distinct(Vs0), Vs ins -5..5, dsum(Vs, D), sum(Vs, S), S in 0..sup, [0|_] = Vs, labeling([min], [D]), label(Vs).
