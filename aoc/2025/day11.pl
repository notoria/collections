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

graph_from_line(L, VVs) :-
    phrase(graph_from_line(VVs), L).

graph_from_line(V-Vs) -->
    map(identity, V), ": ", !, map(split(' '), Vs),
    { list_map(dif(':'), V) }.

graph_from_chars(Cs, G) :-
    phrase(map(line, Ls), Cs),
    list_map(graph_from_line, Ls, G0),
    list_append(G0, ["out"-[]], G).

path(G, V0, V) -->
    [V0],
    {   avlt_empty(Us0),
        list_element(G, V0-_),
        avlt_insert(V0, [], Us0, Us)
    },
    '@path'(Us, G, V0, V).

'@path'(_Us, _, V, V) --> [].
'@path'(Us0, G, V0, V) -->
    [V1],
    {   list_element(G, V0-Vs0),
        list_element(Vs0, V1),
        \+ avlt_search(Us0, V1, _),
        avlt_insert(V1, [], Us0, Us)
    },
    '@path'(Us, G, V1, V).

part1 :-
    % phrase_from_file(map(identity, Cs0), [type(text)], "examples/11_1"), !,
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/11"), !,
    graph_from_chars(Cs0, G),
    % portray_clause(user_error, G),
    % phrase(path(G, "you", "out"), Path), portray_clause(user_error, Path),
    countall(phrase(path(G, "you", "out"), _), N),
    portray_clause(user_output, N),
    false.

svr_out0(G, Vs) :-
    phrase(path(G, "svr", "out"), Vs),
    list_element(Vs, "dac"),
    list_element(Vs, "fft").

svr_out1(G, Vs) :-
    phrase(path(G, "svr", "dac"), Vs0),
    list_map(dif("fft"), Vs0),
    phrase(path(G, "dac", "fft"), [_|Vs1]),
    list_append(Vs0, Vs1, Ws), '$uniques'(Ws, Ws),
    phrase(path(G, "fft", "out"), [_|Vs2]),
    list_append([Vs0,Vs1,Vs2], Vs), '$uniques'(Vs, Vs).
svr_out1(G, Vs) :-
    phrase(path(G, "svr", "fft"), Vs0),
    list_map(dif("dac"), Vs0),
    phrase(path(G, "fft", "dac"), [_|Vs1]),
    list_append(Vs0, Vs1, Ws), '$uniques'(Ws, Ws),
    phrase(path(G, "dac", "out"), [_|Vs2]),
    list_append([Vs0,Vs1,Vs2], Vs), '$uniques'(Vs, Vs).

path2(G, V-Us, V-Us) --> { list_element(G, V-_) }.
path2(G, V0-Us0, V-Us) -->
    [V0],
    {   list_element(G, V0-Vs0),
        list_element(Vs0, V1),
        \+ avlt_search(Us0, V1, _),
        avlt_insert(V1, [], Us0, Us1)
    },
    path2(G, V1-Us1, V-Us).

svr_out2(G, Vs) :-
    avlt_empty(Us0),
    phrase(path2(G, "svr"-Us0, "fft"-Us1), Vs, Vs0),
    phrase(path2(G, "fft"-Us1, "dac"-Us2), Vs0, Vs1),
    phrase(path2(G, "dac"-Us2, "out"-_), Vs1).
svr_out2(G, Vs) :-
    avlt_empty(Us0),
    phrase(path2(G, "svr"-Us0, "dac"-Us1), Vs, Vs0),
    phrase(path2(G, "dac"-Us1, "fft"-Us2), Vs0, Vs1),
    phrase(path2(G, "fft"-Us2, "out"-_), Vs1).

part2 :-
    % phrase_from_file(map(identity, Cs0), [type(text)], "examples/11_2"), !,
    phrase_from_file(map(identity, Cs0), [type(text)], "inputs/11"), !,
    graph_from_chars(Cs0, G),
    % portray_clause(user_error, G),
    % phrase(path(G, "you", "out"), Path), portray_clause(user_error, Path),
    countall(svr_out2(G, _), N),
    portray_clause(user_output, N),
    false.

