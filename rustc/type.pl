% `struct` only one.

type(usize).
% Vec<T>
type('Vec'(ptr(*(mut,T)),len(usize),cap(usize))).
type(*(con,usize)).
type(*(mut,isize)).
type('$tuple').
type('$tuple'(usize)).
type('Option'('None')).
type('Option'('Some'(usize))).
type(&(shared,isize)).
type(&(unique,usize)).

% Value.

value(16).
value('Vec'(ptr(Place),len(1),cap(1))).
value([0,2]).
value([1]).
value('$tuple').
value('$tuple'(2)).
value('Option'('None')).
value('Option'('Some'(3))).
value(&(shared,Place)).
value(&(unique,Place)).

% Type-Place
