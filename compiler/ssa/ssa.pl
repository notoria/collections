% function(BBs)
% BB = [I|Is]
% V = phi([BBIs])

instruction(V = phi(VBBIs)) :-
    register(V),
    list_map(term_arg0(0), VBBIs, Vs),
    list_map(r_or_c, Vs),
    list_map(term_arg0(1), VBBIs, BBIs),
    list_map(integer, BBIs).
instruction(return).
instruction(branch).

r_or_c(T) :-
    register(T).
r_or_c(T) :-
    constant(T).

register(v(I)) :-
    integer(I).

constant(c(I)) :-
    integer(I).
