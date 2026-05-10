:- library("list").

% Source: https://stackoverflow.com/questions/26946133/definition-of-reflexive-transitive-closure

closure0(R_2, A0, A) :-
   closure0(R_2, A0, A, [A0]).

closure(R_2, A0, A) :-
   call(R_2, A0, A1),
   closure0(R_2, A1, A, [A1,A0]).

closure0(_R_2, A, A, _).
closure0(R_2, A0, A, As) :-
   call(R_2, A0, A1),
   list_map(dif(A1), As),
   % non_member(A1, As),
   closure0(R_2, A1, A, [A1|As]).

non_member(_E, []).
non_member(E, [A|As]) :-
   dif(E, A),
   non_member(E, As).
