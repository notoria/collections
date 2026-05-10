:- module(time, [time/1]).

:- use_module(library(format)).
:- use_module(library(iso_ext)).

:- meta_predicate time(0).

time(Goal) :-
    '$cpu_now'(T0),
    setup_call_cleanup(
        bb_put('$time', T0),
        call(Goal),
        Last = true
    ),
    '$cpu_now'(T1),
    bb_get('$time', T2),
    Time is T1 - T2,
    format("   % CPU time: ~3f seconds\n", [Time]),
    (   Last \== true ->
        (   true
        ;   '$cpu_now'(T3),
            % Remove the time of the other goals after `time(Goal)`
            bb_put('$time', T3),
            false
        )
    ;   true
    ).
