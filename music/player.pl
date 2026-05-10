:- library("dcg").
:- library("pio").

identity(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

sleep(Cs) --> "sleep", " ", map(identity, Cs), ";", "\n".

pluck(Cs) --> "pluck", " ", map(identity, Cs).
synth(Cs) --> "synth", " ", map(identity, Cs).

space(G__1, E) --> " ", call(G__1, E).

notes(Duration, Notes) -->
    "play -q -n", " ", synth(Duration), map(space(pluck), Notes), ";", "\n".

% "0.0625"
% "0.125"
% "0.25"
% "0.5"
% "1.0"

sequence(Cs, Nss) --> map(notes(Cs), Nss).

music -->
    map(notes("0.25"), [["C4"],["C4"],["G4"],["G4"]]),
    map(notes("0.25"), [["A4"],["A4"]]), notes("0.5", ["G4"]),
    map(notes("0.25"), [["F4"],["F4"],["E4"],["E4"]]),
    map(notes("0.25"), [["D4"],["D4"]]), notes("0.5", ["C4"]),

    map(notes("0.25"), [["G4"],["G4"],["F4"],["F4"]]),
    map(notes("0.25"), [["E4"],["E4"]]), notes("0.5", ["D4"]),
    map(notes("0.25"), [["G4"],["G4"],["F4"],["F4"]]),
    map(notes("0.25"), [["E4"],["E4"]]), notes("0.5", ["D4"]),

    map(notes("0.25"), [["C4"],["C4"],["G4"],["G4"]]),
    map(notes("0.25"), [["A4"],["A4"]]), notes("0.5", ["G4"]),
    map(notes("0.25"), [["F4"],["F4"],["E4"],["E4"]]),
    map(notes("0.25"), [["D4"],["D4"]]), notes("0.5", ["C4"]),

    [].

test :-
    stream_property(So, alias(user_output)),
    phrase_to_stream(music, So),
    '$stream_flush'(So).

% ordines -t halt -l player -g test | sh
