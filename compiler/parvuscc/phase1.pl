:- library("dcg").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    5.1.1 Translation phase 1
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% Trigraph sequences are replaced by corresponding single-character internal
% representations.

phase1(Cs0, Cs) :-
    phrase(phase1(Cs0), Cs).

phase1(Cs) -->
    { \+ ground(Cs) }, !,
    { throw(error(instantiation_error,phase1//1)) }.
phase1(Cs) -->
    phase1_(Cs).

% TODO: Benchmarck.

% phase1_([])                --> [].
% phase1_(['?','?', '='|Cs]) --> !, "#", phase1_(Cs).
% phase1_(['?','?', '('|Cs]) --> !, "[", phase1_(Cs).
% phase1_(['?','?', '/'|Cs]) --> !, [\], phase1_(Cs).
% phase1_(['?','?', ')'|Cs]) --> !, "]", phase1_(Cs).
% phase1_(['?','?',''''|Cs]) --> !, "^", phase1_(Cs).
% phase1_(['?','?', '<'|Cs]) --> !, "{", phase1_(Cs).
% phase1_(['?','?', '!'|Cs]) --> !, "|", phase1_(Cs).
% phase1_(['?','?', '>'|Cs]) --> !, "}", phase1_(Cs).
% phase1_(['?','?', '-'|Cs]) --> !, "~", phase1_(Cs).
% phase1_([C|Cs])            --> [C], phase1_(Cs).

phase1_([])             --> [].
phase1_(['?','?',C|Cs]) --> !, phase1_(C, Cs).
phase1_([C|Cs])         --> [C], phase1_(Cs).

phase1_('=', Cs)  --> !, "#", phase1_(Cs).
phase1_('(', Cs)  --> !, "[", phase1_(Cs).
phase1_('/', Cs)  --> !, [\], phase1_(Cs).
phase1_(')', Cs)  --> !, "]", phase1_(Cs).
phase1_('''', Cs) --> !, "^", phase1_(Cs).
phase1_('<', Cs)  --> !, "{", phase1_(Cs).
phase1_('!', Cs)  --> !, "|", phase1_(Cs).
phase1_('>', Cs)  --> !, "}", phase1_(Cs).
phase1_('-', Cs)  --> !, "~", phase1_(Cs).
phase1_(C, Cs)    --> ['?','?',C], phase1_(Cs).
