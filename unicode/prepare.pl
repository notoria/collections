:- library("format").
:- library("dcg").
:- library("list").
:- library("reif").
:- library("pio").
:- library("is").
:- op(450, xfx, ..).
:- flag(occurs_check, false).


identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

eos([], []).

line(Cs0, [C|Cs1], Cs) :-
    '@line'(Cs0, [C|Cs1], Cs).

'@line'(Cs0, [], []) :-
    Cs0 = [].
'@line'(Cs0, [C|Cs1], Cs) :-
    if_(C='\n', '@line0'(Cs0, [C|Cs1], Cs), '@line1'(Cs0, [C|Cs1], Cs)).

'@line0'([], [_|Cs], Cs).

'@line1'([C|Cs0], [C|Cs1], Cs) :-
    '@line'(Cs0, Cs1, Cs).

column(Cs0, [C|Cs1], Cs) :-
    '@column'(Cs0, [C|Cs1], Cs), !.

'@column'(Cs0, [], []) :-
    Cs0 = [].
'@column'(Cs0, [C|Cs1], Cs) :-
    if_(C=(;), '@column0'(Cs0, [C|Cs1], Cs), '@column1'(Cs0, [C|Cs1], Cs)).

'@column0'([], [_|Cs], Cs).

'@column1'([C|Cs0], [C|Cs1], Cs) :-
    '@column'(Cs0, Cs1, Cs).

columns(Cs, Css) :-
    phrase(map(column, Css), Cs), !.

split(C, Cs, Css) :-
    phrase(map('@split'(C), Css), Cs), !.
% split(_, [], []).
% split(C, [C0|Cs0], Css) :-
%     list_foldl('@split'(C), Css, [C0|Cs0], []).

'@split'(C, Cs0, [C1|Cs1], Cs) :-
    '@@split'(C, Cs0, [C1|Cs1], Cs).

'@@split'(_, [], [], []).
'@@split'(C, Cs0, [C1|Cs1], Cs) :-
    if_(C=C1,
        '@split_then'(C, Cs0, [C1|Cs1], Cs),
        '@split_else'(C, Cs0, [C1|Cs1], Cs)
    ).

'@split_then'(C, [], [C|Cs], Cs).

'@split_else'(C, [C0|Cs0], [C0|Cs1], Cs) :-
    '@@split'(C, Cs0, Cs1, Cs).

term_expansion(hex) -->
    findall(hex(C), list_element("0123456789AaBbCcDdEeFf", C)).

hex.

code([C|Cs]) --> [C], { hex(C) }, '@code'(Cs).

'@code'([]) --> eos.
'@code'([]), [C] --> [C], { \+ hex(C) }.
'@code'([C|Cs]) --> [C], { hex(C) }, '@code'(Cs).

prepare0(s(Cs,Ns,Ks), Cs, Ns, Ks).

prepare1(Es, D) :-
    D =.. [s|Es].

data(Ds) -->
    { \+ ground(Ds), throw(error(instantiation_error,data//1)) }.
data([]) --> [].
data([s(Cs,_,Ks)|Ds]) -->
    '@data'(Ds, s(Cs,Cs,Ks)).

'@data'([], s(Cs0,Cs1,Ks0)) -->
    '@dump'(Cs0, Cs1, Ks0).
'@data'([s(Cs2,Ns0,Ks),s(Cs3,Ns1,Ks)|Ds], s(Cs0,Cs1,Ks0)) -->
    { list_append(_, "First>", Ns0), list_append(_, "Last>", Ns1) }, !,
    dump(s(Cs0,Cs1,Ks0), s(Cs2,Cs3,Ks), S),
    '@data'(Ds, S).
'@data'([s(Cs,_,Ks)|Ds], s(Cs0,Cs1,Ks0)) -->
    dump(s(Cs0,Cs1,Ks0), s(Cs,Cs,Ks), S),
    '@data'(Ds, S).
% '@data'([s(Cs2,_,Ks)|Ds], s(Cs0,Cs1,Ks)) -->
%     {   number_chars(Co0, ['0','x'|Cs1]),
%         number_chars(Co1, ['0','x'|Cs2]),
%         Co1 is Co0+1
%     }, !,
%     '@data'(Ds, s(Cs0,Cs2,Ks)).
% '@data'([s(Cs2,_,Ks)|Ds], s(Cs0,Cs1,Ks0)) -->
%     '@dump'(Cs0, Cs1, Ks0),
%     '@data'(Ds, s(Cs2,Cs2,Ks)).

dump(s(Cs0,Cs1,Ks), s(Cs2,Cs3,Ks), S) -->
    {   number_chars(Co0, ['0','x'|Cs1]),
        number_chars(Co1, ['0','x'|Cs2]),
        Co1 is Co0+1
    }, !,
    { S = s(Cs0,Cs3,Ks) }.
dump(s(Cs0,Cs1,Ks), S, S) -->
    '@dump'(Cs0, Cs1, Ks).

'@dump'(Cs, Cs, Ks) -->
    !,
    "unicode({0x", map(identity, Cs), "}, """,
    map(identity, Ks), """).\n".
'@dump'(Cs0, Cs1, Ks) -->
    "unicode(0x", map(identity, Cs0), "..0x", map(identity, Cs1), ", """,
    map(identity, Ks), """).\n".

generate :-
    once(phrase_from_file(map(line, Css), [type(text)], "UnicodeData.txt")),
    list_length(Css, N),
    portray_clause(user_error, loaded(N)),
    % list_map(split(;), Css, Csss),
    list_map(columns, Css, Csss),
    list_map(list_nth0(0), Csss, Codes),
    list_map(list_nth0(1), Csss, Names),
    list_map(list_nth0(2), Csss, GCs),
    list_equisized(GCs, Ds),
    % list_map(prepare0, Ds, Codes, Names, GCs),
    list_transpose([Codes,Names,GCs], Ds0),
    list_map(prepare1, Ds0, Ds),
    phrase(data(Ds), Cs),
    phrase_to_file(map(identity, Cs), [type(text)], "unicode.pl"),
    false.
% ordines -t halt -l prepare -g generate
