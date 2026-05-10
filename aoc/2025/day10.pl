:- library("avlt").
:- library("list").
:- library("is").
:- library("dcg").
:- library("pio").
:- library("format").
:- library("fold").
:- include("tools").
:- flag(occurs_check, false).

split(C, Cs, Css) :-
    phrase(map(split(C), Css), Cs).

number_from_chars(Cs, N) :-
    number_chars(N, Cs).

number_from_thars(Cs0, Ns) :-
    list_append(["(",Cs1,")"], Cs0),
    phrase(map(split(','), Css2), Cs1),
    list_map(number_from_chars, Css2, Ns).

base(B, D, S0, S) :-
    S is B*S0+D.

tmap('.', 0).
tmap('#', 1).

target_buttons_joltage_from_chars(Css, s(T,Bs,Js)) :-
    list_append([T0|Bs0], [Js0], Css),
    %
    list_append(["[",T1,"]"], T0),
    list_map(tmap, T1, T2),
    list_reversed(T2, R2),
    list_foldl(base(2), R2, 0, T),
    %
    list_map(number_from_thars, Bs0, Bs),
    %
    list_append(["{",Js1,"}"], Js0),
    phrase(map(split(','), Js2), Js1),
    list_map(number_from_chars, Js2, Js), !.

presses1(s(T,Bs,_), Ns) :-
    findall(N, '@presses1'(T, Bs, N), Ns0),
    list_sorted(@=<, Ns0, Ns).

'@presses1'(T, Bs, N) :-
    list_split(Bs, _, Bs0),
    list_length(Bs0, N),
    list_foldl(press1, Bs0, 0, T).

press1(Bs, S0, S) :-
    list_foldl('@press1', Bs, S0, S).

'@press1'(B, S0, S) :-
    S is xor(S0,1<<B).

part1 :-
    % phrase_from_file(map(identity, Cs0), [type(text)], "examples/10"), !,
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/10"), !,
    phrase(map(line, Ls0), Cs0),
    list_map(split(' '), Ls0, Css0),
    list_map(target_buttons_joltage_from_chars, Css0, Qs),
    % list_map(portray_clause(user_error), Qs),
    list_map(presses1, Qs, Nss),
    portray_clause(user_error, Nss),
    list_map(list_nth0(0), Nss, Ns),
    list_foldl('$integer_add', Ns, 0, N),
    portray_clause(user_output, N),
    false.

presses2(s(_,Bs0,Js0), N) :-
    list_length(Js0, S),
    list_sorted(@=<, Bs0, Bs),
    list_foldl('$integer_max', Js0, 0, L),
    list_foldl('$integer_add', Js0, 0, U),
    between(L, U, N),
    % list_length(Bs0, N),
    portray_clause(user_error, Bs-Js0),
    prepare2(Js0, Js1),
    % list_element(Bs, B), Bs0 = [B|_], list_chain(more2(Bs), Bs0),
    % list_map(list_element(Bs), Bs0), list_sorted(@=<, Bs0, Bs0),
    % list_foldl(press2(Bs), Bs0, Js1, Js2),
    list_element(Bs, B), foldl(press2(Bs), s(Js1,0,B,0), s(Js2,N,_,S)),
    % \+ (avlt_search(Js2, _, V), dif(V, 0)),
    avlt_list(in, lr, value, Js2, Js),
    list_map(=(0), Js).

prepare2(Js0, Js) :-
    avlt_empty(Js1),
    list_foldl(insert, Js0, 0-Js1, _-Js).

insert(N, I0-Js0, I-Js) :-
    succ(I0, I),
    avlt_insert(I0, N, Js0, Js).

more2(Bs, B0, B) :-
    list_element(Bs, B),
    B0 @=< B.

press2(_, S0, _) :-
    term_arg0(0, S0, Js0),
    term_arg0(1, S0, N0),
    avlt_list(in, lr, value, Js0, Js1),
    list_sorted(@=<, Js1, Js),
    Zs = [_,_,_,_,_], list_append(Zs, _, [_|Zs]),
    list_append(Zs, _, Js),
    portray_clause(user_error, N0-Js1),
    false.
press2(Bs, s(Js0,N0,B0,Z0), s(Js,N,B,Z)) :-
    succ(N0, N),
    list_element(Bs, B),
    B0 @=< B,
    list_foldl('@press2', B0, Js0-Z0, Js-Z).

press2(_Bs, B, Js0, Js) :-
    % list_element(Bs, B), B0 @=< B,
    list_foldl('@press2', B, Js0, Js).

'@press2'(I, Js0-Z0, Js-Z) :-
    avlt_search(Js0, I, N0),
    succ(N, N0),
    Z is Z0+(1-sign(N)),
    avlt_insert(I, N, Js0, Js).

part2 :-
    % phrase_from_file(map(identity, Cs0), [type(text)], "examples/10"), !,
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/10"), !,
    phrase(map(line, Ls0), Cs0),
    list_map(split(' '), Ls0, Css0),
    list_map(target_buttons_joltage_from_chars, Css0, Qs),
    list_map(presses2, Qs, Ns),
    list_foldl('$integer_add', Ns, 0, N),
    portray_clause(user_error, Ns),
    portray_clause(user_output, N),
    false.
