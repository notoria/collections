:- library("dcg").
:- library("fold").
:- library("list").


'@@solve'(L, U, Is1, Is0, Is) :-
    Is1 = [_|_],
    list_append(Is1, Is, Is0),
    list_foldl('$integer_add', Is1, 0, S),
    between(L, U, S).

'@solve'(_, _, []) --> [].
'@solve'(L, U, [I0|Is0]) -->
    [Is1],
    {   Is1 = [_|_],
        list_append(Is1, Is, [I0|Is0]),
        list_foldl('$integer_add', Is1, 0, S),
        between(L, U, S)
    },
    '@solve'(L, U, Is).

solve(L, Is, Iss) :-
    Isss = [_|_],
    foldl('$integer_add'(1), L, U),
    % findall(Iss, phrase('@solve'(L, U, Is), Iss), Isss), !,
    findall(Iss, list_foldl('@@solve'(L, U), Iss, Is, []), Isss), !,
    list_element(Isss, Iss).
