:- library("dcg").
:- library("list").
:- include("tools").


phase0(Cs, Ts) :-
    phrase(phase0(Cs), Ts).

phase0(Cs) -->
    { \+ ground(Cs) }, !,
    { throw(error(instantiation_error,phase0)) }.
phase0(Cs) -->
    phase0_(Cs).

phase0_([]) --> [].
phase0_([C0|Cs0]) -->
    { phrase(phase0_token(T), [C0|Cs0], Cs) }, !,
    [T],
    phase0_(Cs).

phase0_token(whitespace([C|Cs])) -->
    eager(phase0_goal(whitespace), Cs).
phase0_token(identifier([C|Cs])) -->
    [C],
    { char_type(C, alphabetic) ; C = '_' },
    eager(phase0_goal(alphanumeric), Cs).
phase0_token(comment(C)) --> phase0_comment(C).
phase0_token(semi) --> ";".
phase0_token(comma) --> ",".
phase0_token(dot) --> ".".
phase0_token(open_paren) --> "(".
phase0_token(close_paren) --> ")".
phase0_token(open_brace) --> "{".
phase0_token(close_brace) --> "}".
phase0_token(open_bracket) --> "[".
phase0_token(close_bracket) --> "]".
phase0_token(at) --> "@".
phase0_token(pound) --> "#".
phase0_token(tilde) --> "~".
phase0_token(question) --> "?".
phase0_token(colon) --> ":".
phase0_token(dollar) --> "$".
phase0_token(eq) --> "=".
phase0_token(bang) --> "!".
phase0_token(lt) --> "<".
phase0_token(gt) --> ">".
phase0_token(minus) --> "-".
phase0_token(and) --> "&".
phase0_token(or) --> "|".
phase0_token(plus) --> "+".
phase0_token(star) --> "*".
phase0_token(slash) --> "/".
phase0_token(caret) --> "^".
phase0_token(percent) --> "%".

phase0_goal(G_1, E) --> [E], { call(G_1, E) }.

whitespace(C) :-
    char_type(C, whitespace).
alphabetic(C) :-
    char_type(C, alphabetic).
alphanumeric(C) :-
    char_type(C, alphanumeric).

phase0_comment(line(Cs)) -->
    "//", lazy(any, Cs), "\n", { list_map(dif('\n'), Cs) }.
phase0_comment(block(Cs)) -->
    phase0_comment_block(Cs).
    % "/*", lazy(any, Cs), "*/", { list_map(dif('\n'), Cs) }.

phase0_comment_block(Cs) -->
    "/*", phase0_comment_block(Cs0), "*/", { list_append(["/*",Cs0,"*/"], Cs) }.
phase0_comment_block([C|Cs]]) -->
    [C], phase0_comment_block(Cs).
