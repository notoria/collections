:- op(600, yfx, =>).
:- op(600, xfx, <=>).
:- op(500, yfx, /\).
:- op(500, yfx, \/).
:- op(400, fy, ~).

tableau(Formula, Tableau) :-
    findall(Proof, tableau_(Formula, Proof), Tableau).

tableau_(Formula, Proof) :-
    tableau_([Formula], [], Proof).

% Negation.
tableau_(Formulas0, Proof0, Proof) :-
    list_select(~ ~A, Formulas0, Formulas),
    tableau_([A|Formulas], [alpha(~ ~A)|Proof0], Proof).
% Alpha formula.
tableau_(Formulas0, Proof0, Proof) :-
    list_select(A0, Formulas0, Formulas),
    \+ literal(A0), !,
    alpha(A0, A1, A),
    tableau_([A,A1|Formulas], [alpha(A0)|Proof0], Proof).
% Beta formula.
tableau_(Formulas0, Proof0, Proof) :-
    list_select(A0, Formulas0, Formulas),
    \+ literal(A0), !,
    beta(A0, A),
    tableau_([A|Formulas], [beta(A0)|Proof0], Proof).
tableau_(Formulas, Proof, [End|Proof]) :-
    % map(literal, Formulas), !,
    end(Formulas, End).


literal(A) :-
    atom(A).
literal(~A) :-
    atom(A).

end(Formulas, close) :-
    list_element(Formulas, A),
    list_element(Formulas, ~A),
    !.
end(Formulas, open).

alpha(A0/\A, A0, A).
alpha(~(A0\/A), ~A0, ~A).

beta(A\/_, A).
beta(_\/A, A).
beta(~(A/\_), ~A).
beta(~(_/\A), ~A).

beta(A0\/A, A0, A).
beta(~(A0/\A), ~A0, ~A).
