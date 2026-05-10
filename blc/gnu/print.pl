print(v(N)) -->
    { N @> 9 }, !, { throw(error(representation_error(variable,N),print//1)) }.
print(v(N)) -->
    [A], { C is 0'0+N, char_code(A, C) }.
% print(v(N)) -->
%     { number_chars(N, Cs) },
%     blc_lazy(blc_any, Cs).
print(l(E)) -->
    "\\", print(E).
print(a(E0,E1)) -->
    paren0(E0), paren1(E1).

paren0(v(N)) --> print(v(N)).
paren0(l(E)) --> "(", print(l(E)), ")".
paren0(a(E0,E1)) --> print(a(E0,E1)).

paren1(v(N)) --> print(v(N)).
paren1(l(E)) --> "(", print(l(E)), ")".
paren1(a(E0,E1)) --> "(", print(a(E0,E1)), ")".


