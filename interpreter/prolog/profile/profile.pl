:- library("avlt").
:- library("list").
:- library("reif").
:- library("format").

mi(G, S) :-
    avlt_empty(S0),
    mi([[G]-G], G, S0, S).

mi([], G, S, S).
mi([[]-G|_], G, S, S).
mi([Gs-G|Gss0], G0, S0, S) :-
    step(Gs, G, Gss, Gss0, S0, S1),
    mi(Gss, G0, S1, S).

statistics(PI, S0, S) :-
    if_(avlt_member(S0, PI), avlt_search(S0, PI, C0), C0 = 0),
    succ(C0, C),
    avlt_insert(PI, C, S0, S).

step([], _, Gss, Gss, S, S).
step([G0|Gs0], G, Gss, Gss0, S0, S) :-
    term_functor(G0, F),
    statistics(F, S0, S),
    findall(Gs-G, head_body(G0, Gs, Gs0), Gss, Gss0).


head_body(true, Gs, Gs).
head_body((G0,G1), [G0,G1|Gs], Gs).
head_body(A=A, Gs, Gs).

head_body(select(E0,[E0|Es],Es), Gs, Gs).
head_body(select(E0,[E|Es0],[E|Es]), [select(E0,Es0,Es)|Gs], Gs).

% head_body(q1, [permute1([1,2,3,4,5,6,7,8,9],_),false|Gs], Gs).
head_body(permute1([],[]), Gs, Gs).
head_body(permute1([X|Rest],L), [permute1(Rest,L1),select(X,L,L1)|Gs], Gs).
% head_body(permute1(L0,L), [L0=[],L=[]|Gs], Gs).
% head_body(permute1(L0,L), [L0=[X|Rest],permute1(Rest,L1),select(X,L,L1)|Gs], Gs).

% head_body(q2, [permute2([1,2,3,4,5,6,7,8,9],_),false|Gs], Gs).
head_body(permute2([],[]), Gs, Gs).
head_body(permute2(L,[P|P1]), [select(P,L,L1),permute2(L1,P1)|Gs], Gs).
% head_body(permute2(L,P0), [L=[],P0=[]|Gs], Gs).
% head_body(permute2(L,P0), [P0=[P|P1],select(P,L,L1),permute2(L1,P1)|Gs], Gs).


test1 :-
    mi((permute1([1,2,3,4,5,6,7,8,9],_),false), S),
    avlt_list(in, lr, entry, S, KVs),
    portray_clause(user_output, KVs).

test2 :-
    mi((permute2([1,2,3,4,5,6,7,8,9],_),false), S),
    avlt_list(in, lr, entry, S, KVs),
    portray_clause(user_output, KVs).
