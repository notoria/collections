:- use_module(library(debug)).

:- use_module(library(clpz)).
:- use_module(library(lists)).
:- use_module(library(pairs)).

dep0([
    [0, >=3],
    [1, >=4],
    [2, >=5],
    [3],
    [4]
    % [5] % doesn't exist yet.
]).

dep([
    0-[(3..4)],
    1-[(4..4)],
    2-[(5..4)],

    3-[],
    4-[]
    % 5-[] % doesn't exist yet.
], [(0..2), (3..4)]).

dep_([
    0-[(3..sup)],
    1-[(4..sup)],
    2-[(5..sup)],

    3-[],
    4-[]
    % 5-[] % doesn't exist yet.
], [(0..2), (3..4)]).

