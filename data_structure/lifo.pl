lifo_empty([]).
lifo_insert(E, Es, [E|Es]).
lifo_remove(E, [E|Es], Es).
