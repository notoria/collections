:- use_module(library(debug)).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

seq([]) --> [].
%seq([S|Ss]) --> [S], { dif(S, ' ') }, seq(Ss).
seq([S|Ss]) --> [S], { S \= ' ' }, seq(Ss).

line([L]) --> [L], { dif(L, '\n') }.
line([L|Ls]) --> [L], { dif(L, '\n') },  line(Ls).

lines([]) --> [].
lines([L]) --> line(L).
lines([L|Ls]) --> line(L), "\n", lines(Ls).

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

insert([], [], Ws, Ws).
insert([L|Ls], [V|Vs], Ws0, Ws) :-
    (   catch(number_chars(V, L), _, false) ->
        Ws1 = Ws0
    ;   member(L-V, Ws0) ->
        Ws1 = Ws0
    ;   Ws1 = [L-V|Ws0]
    ),
    insert(Ls, Vs, Ws1, Ws).

wires(Ws, [Ws]) --> [].
wires(Ws0, [Ws0|Wss]) --> [Inst],
    { phrase((seq(A), " -> ", seq(B)), Inst) },
    %{ format("Instruction: ~q\n", [Inst]) },
    {   V #= U,
        [U, V] ins 0..65535,
        insert([A, B], [U, V], Ws0, Ws)
    },
    wires(Ws, Wss).
wires(Ws0, [Ws0|Wss]) --> [Inst],
    { phrase(("NOT ", seq(A), " -> ", seq(B)), Inst) },
    %{ format("Instruction: ~q\n", [Inst]) },
    {   V #= (2^16 - 1) xor U,
        U #= (2^16 - 1) xor V,
        [U, V] ins 0..65535,
        insert([A, B], [U, V], Ws0, Ws)
    },
    wires(Ws, Wss).
wires(Ws0, [Ws0|Wss]) --> [Inst],
    { phrase((seq(A), " RSHIFT ", seq(B), " -> ", seq(C)), Inst) },
    %{ format("Instruction: ~q\n", [Inst]) },
    {   W #= U / 2 ^ V, % W #= U >> V,
        [U, V, W] ins 0..65535,
        insert([A, B, C], [U, V, W], Ws0, Ws)
    },
    wires(Ws, Wss).
wires(Ws0, [Ws0|Wss]) --> [Inst],
    { phrase((seq(A), " LSHIFT ", seq(B), " -> ", seq(C)), Inst) },
    %{ format("Instruction: ~q\n", [Inst]) },
    {   W #= U * 2 ^ V, % W #= U << V,
        [U, V, W] ins 0..65535,
        insert([A, B, C], [U, V, W], Ws0, Ws)
    },
    wires(Ws, Wss).
wires(Ws0, [Ws0|Wss]) --> [Inst],
    { phrase((seq(A), " OR ", seq(B), " -> ", seq(C)), Inst) },
    %{ format("Instruction: ~q\n", [Inst]) },
    {   W #= U \/ V,
        [U, V, W] ins 0..65535,
        insert([A, B, C], [U, V, W], Ws0, Ws)
    },
    wires(Ws, Wss).
wires(Ws0, [Ws0|Wss]) --> [Inst],
    { phrase((seq(A), " AND ", seq(B), " -> ", seq(C)), Inst) },
    %{ format("Instruction: ~q\n", [Inst]) },
    {   W #= U /\ V,
        [U, V, W] ins 0..65535,
        insert([A, B, C], [U, V, W], Ws0, Ws)
    },
    wires(Ws, Wss).

wire([]) --> state(_).
wire([I|Is]) --> state(s(Vs0), s(Vs)),
    %{ format("Instruction: ~q\n", [I]) },
    { ( phrase((seq(A), " -> ", seq(B)), I) ->
        once(V #= U),
        once([U, V] ins 0..65535),
        insert([A, B], [U, V], Vs0, Vs)
      ; phrase(("NOT ", seq(A), " -> ", seq(B)), I) ->
        once(V #= (2^16 - 1) xor U),
        once(U #= (2^16 - 1) xor V),
        once([U, V] ins 0..65535),
        insert([A, B], [U, V], Vs0, Vs)
      ; phrase((seq(A), " RSHIFT ", seq(B), " -> ", seq(C)), I) ->
        once(W #= U / 2 ^ V), % W #= U >> V,
        once([U, V, W] ins 0..65535),
        insert([A, B, C], [U, V, W], Vs0, Vs)
      ; phrase((seq(A), " LSHIFT ", seq(B), " -> ", seq(C)), I) ->
        once(W #= U * 2 ^ V), % W #= U << V,
        once([U, V, W] ins 0..65535),
        insert([A, B, C], [U, V, W], Vs0, Vs)
      ; phrase((seq(A), " OR ", seq(B), " -> ", seq(C)), I) ->
        once(W #= U \/ V),
        once([U, V, W] ins 0..65535),
        insert([A, B, C], [U, V, W], Vs0, Vs)
      ; phrase((seq(A), " AND ", seq(B), " -> ", seq(C)), I) ->
        once(W #= U /\ V),
        once([U, V, W] ins 0..65535),
        insert([A, B, C], [U, V, W], Vs0, Vs)
      ) },
    wire(Is).

last([L], L).
last([_|Ls], L) :-
    last(Ls, L).

answer(1) :-
    once(phrase_from_file(lines(Ls), 'inputs/input07')),
    phrase(wires([], Ws), Ls),
    last(Ws, W),
    setof(V, L^member(L-V, W), Vs),
    length(Vs, Vn),
    format("Number of variables: ~d\n", [Vn]),
    Max #= 2^16 - 1,
    Vs ins 0..Max,
    $member("a"-A, W),
    $member("b"-B, W),
    $member("v"-V, W),
    write([B, V]), nl,
    $label(Vs),
    format("a: ~d\n", [A]).

answer(2) :-
    format("Nothing\n", []).
