stack_empty(q([])).
stack_push(E, q(Es), q([E|Es])).
stack_pop(E, q([E|Es]), q(Es)).
