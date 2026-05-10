:- library("dcg").
:- library("list").

%tag(2, [a|_]) --> "bc".
%tag(2, [b|_]) --> "a".
%tag(2, [c|_]) --> "aaa".
%
%delete(N, Cs) --> { length(Cs, N) }, seq(Cs).
%
%% system(Cs) --> delete(N, Cs0), append_(N, Cs0).
%
%step(N, Cs0) -->
%    {   length(Cs1, N),
%        phrase(seq(Cs1), Cs0, Cs2)
%    }, !,
%    seq(Cs2),
%    next(Cs1).
%step(_, Cs) --> seq(Cs).
%
%next([a|_]) --> "bc".
%next([b|_]) --> "a".
%next([c|_]) --> "aaa".

map(GR__1, []) --> [].
map(GR__1, [E|Es]) --> call(GR__1, E), map(GR__1, Es).

identity(X) --> [X].

tag([a|_]) --> "bc".
tag([b|_]) --> "a".
tag([c|_]) --> "aaa".

step(N, Cs0, Cs) -->
    { list_length(Ds, N) },
    map(identity, Ds),
    { phrase(tag(Ds), Cs0, Cs) }.

system(_, _) --> [].
system(N, Cs0) -->
    step(N, Cs0, Cs), !,
    system(N, Cs).

system(N, Rules, Tag, Word0, Word) :-
    list_length(Cs, N),
    list_append(Cs, Word1, Word0),
    list_element(Rules, Tag-Word2),
    list_append(Tag, _, Cs), !,
    list_append(Word1, Word2, Word).

test :-
    false,
    Cs0 = [a,a,a|Cs],
    phrase(system(2, Cs), Cs0, _),
    writeq(Cs0), nl.
test :-
    list_foldl(system(2, ["a"-"bc","b"-"a","c"-"aaa"]), Tags, "aaa", Word),
    % \+ system(2, ["a"-"bc","b"-"a","c"-"aaa"], _, Word, _),
    writeq(Word-Tags), nl,
    false.
