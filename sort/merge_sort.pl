:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).

sorted_merge([], Bs) --> seq(Bs).
sorted_merge(As, []) --> seq(As).
sorted_merge([A|As], [B|Bs]) -->
    { compare(O, A, B) }, sorted_merge_(O, [A|As],  [B|Bs]).

sorted_merge_(<, [A|As], Bs) --> [A], sorted_merge(As, Bs).
sorted_merge_(=, [A|As], Bs) --> [A], sorted_merge(As, Bs).
sorted_merge_(>, As, [B|Bs]) --> [B], sorted_merge(As, Bs).

split(As, Bs) -->
    seq(Cs),
    {   length(Cs, Cn),
        An is floor(Cn / 2),
        Bn is Cn - An,
        length(As, An),
        length(Bs, Bn),
        phrase((seq(As), seq(Bs)), Cs)
    }.

merge_sort(As0, As) :-
    same_length(As0, As),
    sort_merge_(As0, As), !.

merge_sort_([], []).
merge_sort_([A], [A]).
merge_sort_(As0, As) :-
    length(As0, An0), An0 > 1,
    phrase(split(As1, As2), As0),
    merge_sort_(As1, As3),
    merge_sort_(As2, As4),
    phrase(sorted_merge(As3, As4), As).

nums([]).
nums([A|As]) :-
    length(As, A),
    nums(As).
%?- length(Ns, 1000), nums(Ns), sort_merge(Ns, As).
