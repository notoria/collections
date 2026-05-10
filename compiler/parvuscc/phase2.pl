:- library("dcg").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    5.1.1 Translation phase 2
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% Each instance of a backslash character (\) immediately followed by a
% new-line character is deleted, splicing physical source lines to form
% logical source lines.

phase2(Cs0, Cs) :-
    phrase(phase2(Cs0), Cs).

phase2(Cs) -->
    { \+ ground(Cs) }, !,
    { throw(error(instantiation_error,phase2//1)) }.
phase2(Cs) -->
    phase2_(Cs).

phase2_([])          --> [].
phase2_([\,'\n'|Cs]) --> !, phase2_(Cs).
phase2_([C|Cs])      --> [C], phase2_(Cs).

% Interesting but not functional.
% eos_([], []).
% eos --> call(eos_).

% phase2      --> "\\\n", !, phase2.
% phase2, [C] --> [C], !, phase2.
% phase2      --> [].

% phase2([]) --> [].
% phase2([C0,C|Cs]) -->
%     if_(dif([C0,C], "\\\n"), ([C0], phase2([C|Cs])), phase2(Cs)).

% phase2([], []).
% phase2([C0|Cs0], Cs) :-
%     phase2_(C0, Cs0, Cs).
% 
% phase2_(C0, [], [C0]).
% phase2_(C0, [C1|Cs0], Cs) :-
%     if_(dif([C0,C1], "\\\n"),
%         (Cs = [C0|Cs1], phase2_(C1, Cs0, Cs1)),
%         phase2(Cs0, Cs)
%     ).
