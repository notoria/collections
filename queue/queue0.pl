% issue: After the operation, the previous state is invalid.

queue_empty(q(Es,Es)).

enqueue(E, q(Es0,[E|Es]), q(Es0,Es)).

dequeue(E, q([E|Es0],Es), q(Es0,Es)) :-
    variable(Es).

queue_pop(E, q([E|Es]), q(Es)).
