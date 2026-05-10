:- library("avlt").
:- library("list").
:- library("is").
:- library("dcg").
:- library("pio").
:- library("format").
:- library("fold").
:- include("tools").
:- flag(occurs_check, false).

split(C, Cs, Css) :-
    phrase(map(split(C), Css), Cs).

number_from_chars(Cs, N) :-
    number_chars(N, Cs).

areas([]) --> [].
areas([V|Vs]) -->
    map(area(V), Vs),
    areas(Vs).

area(V0, V1) -->
    {   Ds0 = [_,_],
        list_map('$integer_add', Ds0, V0, V1),
        list_map('$integer_abs', Ds0, Ds1),
        list_map('$integer_add'(1), Ds1, Ds2),
        list_foldl('$integer_mul', Ds2, 1, A)
    },
    [A].

part1 :-
    % phrase_from_file(map(identity, Cs0), [type(text)], "examples/09"), !,
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/09"), !,
    phrase(map(line, Ls0), Cs0),
    list_map(split(','), Ls0, Css0),
    list_map(list_map(number_from_chars), Css0, Vs),
    % portray_clause(user_error, Vs),
    phrase(areas(Vs), As),
    list_foldl('$integer_max', As, 0, A),
    portray_clause(user_output, A),
    false.

% Source: https://stackoverflow.com/questions/1165647/how-to-determine-if-a-list-of-polygon-points-are-in-clockwise-order
orientation(Vs, O) :-
    phrase('@orientation'(Vs), Ns),
    list_foldl('$integer_add', Ns, 0, N),
    '$integer_sgn'(N, O).

'@orientation'([]) --> [].
'@orientation'([V|Vs]) -->
    map('@orientation'(V), Vs),
    '@orientation'(Vs).

'@orientation'([X0,Y0], [X1,Y1]) -->
    { R is (X1-X0)*(Y1+Y0) }, [R].

part2 :-
    phrase_from_file(map(identity, Cs0), [type(text)], "examples/09"), !,
    % phrase_from_file(map(identity, Cs0), [type(text)], "inputs/09"), !,
    phrase(map(line, Ls0), Cs0),
    list_map(split(','), Ls0, Css0),
    list_map(list_map(number_from_chars), Css0, Vs),
    % portray_clause(user_error, Vs),
    orientation(Vs, O),
    portray_clause(user_error, O),
    false.
