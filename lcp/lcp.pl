% https://www.reddit.com/r/prolog/comments/hqzd84/coding_challenge_16_2_weeks_longest_common_prefix/
:- use_module(library(debug)).
:- use_module(library(clpz)).
:- use_module(library(lists)).

min([M], M).
min([M0, M1|Ms], M) :-
    min_([M1|Ms], M0, M).

min_([], M, M).
min_([M1|Ms], M0, M) :-
    M2 #= min(M1, M0),
    min_(Ms, M2, M).

lcp(Lss, Ms) :-
    $maplist(reverse, Lss, RevLss),
    $maplist(length, Lss, Lengths),
    min(Lengths, Min),
    M in 1..Min,
    labeling([down], [M]),
    length(Ms, M),
    reverse(Ms, RevMs),
    $rev_lcp_(RevLss, RevMs).

rev_lcp_([Ls], Ms) :-
    $append(_, Ms, Ls).
rev_lcp_([Ls|Lss], Ms) :-
    $append(_, Ms, Ls),
    $rev_lcp_(Lss, Ms).
