:- library("dcg").
:- library("list").
:- op(600, yfx, =>).
:- op(600, xfx, <=>).
:- op(500, yfx, /\).
:- op(500, yfx, \/).
:- op(400, fy, ~).

tableau(Formula, Proves) :-
    findall(Proof, phrase(tableau_([Formula]), Proof), Proves).


tableau_(Formulas0) --> end(Formulas0), !.
tableau_(Formulas0) --> neg(Formulas0, Formulas), !, tableau_(Formulas).
tableau_(Formulas0) --> alpha(Formulas0, Formulas), !, tableau_(Formulas).
tableau_(Formulas0) --> beta(Formulas0, Formulas), tableau_(Formulas).


end(Formulas) -->
    { list_element(Formulas, A), list_element(Formulas, ~A) }, !, [close].
end(Formulas) -->
    { list_map(literal, Formulas) }, !, [open].

neg(Formulas0, [A|Formulas]) -->
    [alpha(~ ~A)], { list_select(~ ~A, Formulas0, Formulas) }, !.

alpha(Formulas0, [A0,A|Formulas]) -->
    [alpha(A0/\A)], { list_select(A0/\A, Formulas0, Formulas) }, !.
alpha(Formulas0, [~A0,~A|Formulas]) -->
    [alpha(~ (A0/\A))], { list_select(~ (A0/\A), Formulas0, Formulas) }, !.

beta(Formulas0, [B|Formulas]) -->
    [beta(A0\/A)],
    { list_select(A0\/A, Formulas0, Formulas), !, list_element([A0,A], B) }.
beta(Formulas0, [B|Formulas]) -->
    [beta(~ (A0/\A))],
    { list_select(~ (A0/\A), Formulas0, Formulas), !, list_element([~A0,~A], B) }.

literal(A) :-
    atom(A), !.
literal(~A) :-
    atom(A).
