:- library("dcg").
:- library("list").
:- include("token").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    5.1.1 Translation phase 3
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% Decomposition into preprocessing tokens and sequences of white-space
% characters (including comments).

phase3(Cs, Ts) :-
    phase3_0(Cs, Ts0),
    phase3_1(Ts0, Ts).

phase3_0(Cs, Ts) :-
    phrase(phase3_0(Cs), Ts).

phase3_0(Cs) -->
    { \+ ground(Cs) }, !,
    { throw(error(instantiation_error,phase3_0//1)) }.
phase3_0(Cs) -->
    phase3_0_(Cs).

phase3_0_([]) --> [].
phase3_0_([C0|Cs0]) -->
    { phrase(token_whitespace([C1|Cs1]), [C0|Cs0], Cs) }, !,
    [whitespace([C1|Cs1])],
    phase3_0_(Cs).
phase3_0_([C0|Cs0]) -->
    { phrase(token_comment(C), [C0|Cs0], Cs) }, !,
    [comment(C)],
    phase3_0_(Cs).
phase3_0_([C0|Cs0]) -->
    { phrase(phase3_token(Kind, T), [C0|Cs0], Cs) }, !,
    [token(Kind,T)],
    phase3_0_(Cs).
phase3_0_([C|Cs]) -->
    { throw(error(domain_error(token,[C|Cs]),phase3_0//1)) }.

% phase3_token(Kind, T) --> call(phase3_token_(Kind, T)).

% phase3_token_(header, T, Cs0, Cs) :-
%     writeq(header), nl,
%     time(phrase(token_header(T), Cs0, Cs)).
% phase3_token_(identifier, T, Cs0, Cs) :-
%     writeq(identifier), nl,
%     time(phrase(token_identifier(T), Cs0, Cs)).
% phase3_token_(number, T, Cs0, Cs) :-
%     writeq(number), nl,
%     time(phrase(token_number(T), Cs0, Cs)).
% phase3_token_(character, T, Cs0, Cs) :-
%     writeq(character), nl,
%     time(phrase(token_character(T), Cs0, Cs)).
% phase3_token_(string, T, Cs0, Cs) :-
%     writeq(string), nl,
%     time(phrase(token_string(T), Cs0, Cs)).
% phase3_token_(punctuator, T, Cs0, Cs) :-
%     writeq(punctuator), nl,
%     time(phrase(token_punctuator(T), Cs0, Cs)).


% Each comment is replaced by one space character. New-line characters are
% retained. Each sequence of white-space characters other than new-line is
% replaced by one space character.

phase3_1(Ts0, Ts) :-
    phrase(phase3_1(Ts0), Ts).

phase3_1(Ts) -->
    { \+ ground(Ts) }, !,
    { throw(error(instantiation_error,phase3_1//1)) }.
phase3_1(Ts) -->
    phase3_1_(Ts).

phase3_1_([]) --> [].
phase3_1_([comment(_)|Ts]) -->
    !, [space], phase3_1_space(Ts).
phase3_1_([whitespace(['\n'|Cs])|Ts]) -->
    !, [newline], phase3_1_([whitespace(Cs)|Ts]).
phase3_1_([whitespace([_|Cs])|Ts]) -->
    !, [space], phase3_1_space([whitespace(Cs)|Ts]).
phase3_1_([whitespace([])|Ts]) -->
    !, phase3_1_space(Ts).
phase3_1_([T|Ts]) --> [T], phase3_1_(Ts).

phase3_1_space([whitespace(['\n'|Cs])|Ts]) -->
    !, [newline], phase3_1_([whitespace(Cs)|Ts]).
phase3_1_space([whitespace([_|Cs])|Ts]) -->
    !, phase3_1_space([whitespace(Cs)|Ts]).
phase3_1_space([comment(_)|Ts]) -->
    !, phase3_1_space(Ts).
phase3_1_space([whitespace([])|Ts]) -->
    !, phase3_1_space(Ts).
phase3_1_space(Ts) --> phase3_1_(Ts).

timing(T, G__0, S0, S) :-
    time(phrase(G__0, S0, S)),
    portray_clause(user_error, T).

phase3_token(header, T)      --> timing(header, token_header(T)).
phase3_token(identifier, Cs) --> timing(identifier, token_identifier(Cs)).
phase3_token(number, Cs)     --> timing(number, token_number(Cs)).
phase3_token(character, Cs)  --> timing(character, token_character(Cs)).
phase3_token(string, Cs)     --> timing(string, token_string(Cs)).
phase3_token(punctuator, Cs) --> timing(punctuator, token_punctuator(Cs)).
