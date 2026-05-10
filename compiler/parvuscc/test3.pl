:- library("format").
:- library("list").
:- library("pio").
:- include("phase1").
:- include("phase2").
:- include("phase3").
:- include("/tmp/wall_time").

time(G_0) :-
    wall_time(G_0).

q :-
    '$args'(As),
    list_append(_, ["--"|Files], As), !,
    list_element(Files, File),
    once(phrase_from_file(token_lazy(token_any, Cs0), [type(text)], File)),
    portray_clause(user_error, file(File)),
    countall(list_foldl(call, [phase1,phase2,phase3], Cs0, _), N),
    N @> 1,
    portray_clause(user_output, file(File)),
    % time(phase1(Cs0, Cs1)),
    % time(phase2(Cs1, Cs2)),
    % time(phase3(Cs2, Ts)),
    false.

timer(G_2, S0, S) :-
    time(call(G_2, S0, S)).

% find ../../../c -name '*.c' -exec wc -l {} \; 2> /dev/null | grep -E -v 'openssl|rtt|prolog|rtl|curl|dolphin|allocator|voxel|DeepBox|minetest|yuzu|llvm|programs_scripts|terminal' | sort -g -k 1 | head -n -2 | cut -d' ' -f2 | =time -p xargs -n 1 -P 8 ordines -t halt -l test3 -g q --
