:- library("dcg").
:- library("list").
:- library("fold").
:- library("reif").
:- library("is").


fizzbuzz(N) -->
    { N3 is N mod 3, '$term_compare'(R3, 0, N3, _, _) },
    fizz(R3),
    { N5 is N mod 5, '$term_compare'(R5, 0, N5, _, _) },
    buzz(R5).

fizz(=) --> "Fizz".
fizz(<) --> "".

buzz(=) --> "Buzz".
buzz(<) --> "".

'@fizzbuzz'(N, [], Cs) :-
    number_chars(N, Cs).
'@fizzbuzz'(_, [C|Cs], [C|Cs]).

fizzbuzz(N, Cs) :-
    phrase(fizzbuzz(N), Cs0),
    % if_(Cs0=[], term_to_chars(N, [], Cs, []), Cs = Cs0).
    '@fizzbuzz'(N, Cs0, Cs).


test :-
    foldl(succ, 0, N),
    fizzbuzz(N, Cs0),
    list_append(Cs0, "\n", Cs),
    So = stream(1),
    list_map('$stream_put'(char, So), Cs), '$stream_flush'(So),
    false.
% test :-
%     list_length(Es, 100),
%     [0|_] = Es,
%     list_chain(succ, Es),
%     list_map(fizzbuzz, Es, Css),
%     list_map(list_map(put_char(user_output)), Css),
%     false.
