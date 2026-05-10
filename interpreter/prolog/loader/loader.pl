:- library("dcg").
:- library("list").
:- library("format").

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    DCGs.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

loader_identity(E) --> [E].

loader_map(_G__1, []) --> [].
loader_map(G__1, [E|Es]) --> call(G__1, E), loader_map(G__1, Es).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Loader.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

load_from_file(Path) -->
    initial(Q0), directive(include(Path), Q0, _).

load_from_stream(Stream) -->
    initial(Q0), load(Stream, Q0, _).

initial(Q) -->
    {   load(paths([]), Q),
        load(segments(["."]), Q)
    }.

load(S, Q0, Q) -->
    read(S, T), !,
    % { portray_clause(user_error, read(T)) },
    process(T, Q0, Q1),
    load(S, Q1, Q).
load(_, Q, Q) --> [].

read(S, T) -->
    { '$stream_read'(S, _, _, _, T), T \== end_of_file }.

process(T, _, _) -->
    { variable(T) }, !,
    { throw(error(domain_error(invalid,T),process//3)) }.
process((:-T), Q0, Q) -->
    !, directive(T, Q0, Q).
process(T, Q, Q) -->
    [T].

directive(D, _, _) -->
    { variable(D) }, !,
    { throw(error(instantiation_error,directive//3)) }.
directive(include(Path0), Q0, Q) -->
    {   load(segments(Segments0), Q0),
        path_handler(Path0, Path, Segments0, Segments),
        load(paths(Paths), Q0),
        \+ list_element(Paths, Path)
    }, !,
    {   list_foldl(
            call,
            [store(paths([Path|Paths])),store(segments(Segments))],
            Q0,
            Q1
        )
    },
    {   Options = [type(text),reposition(false),eof_action(reset)],
        stream_from_file(Path, [read], Options, Stream),
        execute_cleanup(
            phrase(load(Stream, Q1, Q2), Ts),
            stream_close(Stream, [])
        )
    },
    loader_map(loader_identity, Ts),
    { store(segments(Segments0), Q2, Q) }.
directive(include(_), Q, Q) --> !, [].
directive(library(Path0), Q0, Q) -->
    {   load(segments(Segments0), Q0),
        '$library'(library(Path0), Path1),
        list_append([Path1,"/",Path0], Path2),
        path_handler(Path2, Path, Segments0, Segments),
        load(paths(Paths), Q0),
        \+ list_element(Paths, Path)
    }, !,
    {   list_foldl(
            call,
            [store(paths([Path|Paths])),store(segments(Segments))],
            Q0,
            Q1
        )
    },
    {   Options = [type(text),reposition(false),eof_action(reset)],
        stream_from_file(Path, [read], Options, Stream),
        execute_cleanup(
            phrase(load(Stream, Q1, Q2), Ts),
            stream_close(Stream, [])
        )
    },
    loader_map(loader_identity, Ts),
    { store(segments(Segments0), Q2, Q) }.
directive(library(_), Q, Q) --> !, [].
directive(op(P,S,A), Q, Q) -->
    !,
    { '$op'(P, S, A) }.
directive(flag(F,V), Q, Q) --> !, { '$prolog_flag'(put, F, V) }.
directive(D, Q, Q) -->
    { portray_clause(user_error, unknown_directive(D)) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Path.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

path_handler(Path0, _Path, _Segments0, _Segments) :-
    list_last(Path0, /), !,
    throw(error(domain_error(invalid_path,Path0),path_handler/4)).
% Absolute path case.
path_handler([/|Path0], Path, _, Segments) :-
    !,
    list_foldl(segment, Segments0, Path0, File0),
    \+ list_element(File0, /), !,
    Segments = [""|Segments0],
    file_extension(File0, File), !,
    list_append(Segments, [File], Segments1),
    phrase(join("/", Segments1), Path).
% Relative path case.
path_handler(Path0, Path, Segments0, Segments) :-
    list_foldl(segment, Segments1, Path0, File0),
    \+ list_element(File0, /), !,
    file_extension(File0, File), !,
    list_append(Segments0, Segments1, Segments),
    list_append(Segments, [File], Segments2),
    phrase(join("/", Segments2), Path).

segment(Segment, Path0, Path) :-
    list_append(Segment, [/|Path], Path0).

join(_Cs0, []) --> [].
join(Cs0, [Cs|Css]) -->
    loader_map(loader_identity, Cs), loader_map('@join'(Cs0), Css).

'@join'(Cs0, Cs) -->
    loader_map(loader_identity, Cs0), loader_map(loader_identity, Cs).

file_extension(File0, File) :-
    list_append(_, ".pl", File0), !,
    File = File0.
file_extension(File0, File) :-
    list_append(File0, ".pl", File).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Loader's storage.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

load(paths(Paths), s(Paths,_)).
load(segments(S), s(_,S)).

store(paths(Paths), s(_,S), s(Paths,S)).
store(segments(S), s(Paths,_), s(Paths,S)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Compiler.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

'@compile0'(So, T) :-
    phrase('@portray_clause'(T), Cs0),
    phrase((loader_map(loader_identity, Cs1), "\n"), Cs0),
    phrase('@portray_clause'(Cs1), Cs2),
    % list_map(put_char(user_error), Cs1), '$stream_flush'(user_error),
    phrase(("""", loader_map(loader_identity, Cs3), """.\n"), Cs2),
    phrase(("    ", loader_map(loader_identity, Cs3), "\\\n"), Cs),
    list_map(put_char(So), Cs).

compile0 :-
    Si = user_input,
    So = user_output,
    phrase(load_from_stream(Si), Ts),
    list_map(put_char(So), "'$source'(""\\\n"),
    list_map('@compile'(So), Ts),
    list_map(put_char(So), """).\n"),
    false.

'@compile'(So, T) :-
    phrase('@portray_clause'(T), Cs0),
    phrase((loader_map(loader_identity, Cs1), "\n"), Cs0),
    phrase('@portray_clause'(Cs1), Cs2),
    phrase(("""", loader_map(loader_identity, Cs3), """.\n"), Cs2),
    phrase((loader_map(loader_identity, Cs3), " "), Cs),
    list_map(put_char(So), Cs).

compile :-
    Si = user_input,
    So = user_output,
    phrase(load_from_stream(Si), Ts),
    list_map(put_char(So), "'$source'("""),
    list_map('@compile'(So), Ts),
    list_map(put_char(So), """).\n"),
    false.

% cat mi.pl | ordines -t halt -l loader -g test > /tmp/source.pl

%/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
%    Test.
%- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */
%
%test :-
%    false,
%    phrase(load_from_file("loader.pl"), Ts),
%    list_element(Ts, T),
%    portray_clause(user_output, T),
%    false.
%test :-
%    % false,
%    phrase(load_from_stream(user_input), Ts),
%    list_element(Ts, T),
%    portray_clause(user_output, T),
%    false.
