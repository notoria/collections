:- library("list").

:- op(500, yfx, /\).
:- op(500, yfx, \/).
:- op(200, fy, ~).
:- op(150, fx, #).


literal(#_).
literal(~ #_).

% tableau(Es, _) :-
%     writeq(Es), nl,
%     false.
tableau(Es, Marked) :-
    list_map(literal, Es),
    \+ list_foldl(list_select, [#E,~ #E], Es, _), !,
    Marked = open.
tableau(Es, Marked) :-
    list_map(literal, Es), !,
    % Complementary pair.
    list_foldl(list_select, [#E,~ #E], Es, _),
    Marked = closed(E).
tableau([E0|Es0], Marked) :-
    '@tableau'(E0, Es1),
    list_append(Es0, Es1, Es),
    tableau(Es, Marked).

'@tableau'(E0/\E, [E0,E]).
'@tableau'(E0\/_, [E0]).
'@tableau'(_\/E0, [E0]).
'@tableau'(~E0, [E]) :-
    complement(E0, E).
'@tableau'(#E, [#E]).

complement(~E, E).
complement(#E, ~ #E).
complement(E0/\E1, ~E0\/ ~E1).
complement(E0\/E1, ~E0/\ ~E1).

test :-
    % list_element([#p,~ #p\/ ~ (#p/\ ~ #p),~ #p/\ #p,~ #p], E), !,
    E = (#p\/ ~ #q)/\(#q\/ ~ #p)/\(~ #p\/ ~ #q)/\(#p\/ #q),
    % E = #p /\ ~ # p,
    tableau([E], M),
    writeq(E-M), nl,
    false.
