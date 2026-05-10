% Incorrect implementation.
% Example: `?- fifo_empty(Es0), fifo_insert(E, Es0, Es), fifo_empty(Es0)` fails.

fifo_empty(fifo(Es,Es)) :-
    '$variable'(Es).

fifo_insert(E, fifo(Es0,[E|Es]), fifo(Es0,Es)).

fifo_remove(E, fifo([E|Es0],Es), fifo(Es0,Es)).
