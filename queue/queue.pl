% issue: Multiple representation for the same queue.

queue_empty(q([],[])).

queue_enqueue(E, q(Es0,Es), q([E|Es0],Es)).

queue_dequeue(E, q(Es0,Es1), q(Es2,Es)) :-
    '@queue_dequeue'(E, Es0, Es1, Es2, Es).

'@queue_dequeue'(E, Es0, [], [], Es) :-
    list_reversed(Es0, [E|Es]).
'@queue_dequeue'(E, Es0, [E|Es], Es0, Es).

queue_pop(E, q([E|Es]), q(Es)).
