:- module(dst, []).

state(A,B,C,D) :-
   C=[A|E],
   D=[B|E].
state(A,B,C) :-
   B=[A|D],
   C=[A|D].
seq([],A,B) :-
   A=B.
seq([A|B],C,D) :-
   C=[A|E],
   seq(B,E,D).
end_with_period(".",A,B) :-
   A=['.',C|D],
   \+char_type(C,graphic_token),
   D=B.
end_with_period([A|B],C,D) :-
   C=[A|E],
   end_with_period(B,E,D).
end_with_period(".",A,B) :-
   A=['.'|B].
ws(A,B) :-
   A=[C|D],
   member(C," \n\t"),
   D=E,
   !,
   E=F,
   ws(F,B).
ws(A,B) :-
   A=B.
skip_comment(A,B) :-
   A=['%'|C],
   ...(C,D),
   D=['\n'|E],
   !,
   E=F,
   ws(F,G),
   skip_comment(G,B).
skip_comment(A,B) :-
   A=[/,*|C],
   ...(C,D),
   D=[*,/|E],
   !,
   E=F,
   ws(F,G),
   skip_comment(G,B).
skip_comment(A,B) :-
   A=B.
...(A,B) :-
   A=B.
...(A,B) :-
   A=[C|D],
   ...(D,B).
skip(A,B) :-
   ws(A,C),
   skip_comment(C,D),
   ws(D,B).
clauses([],A,B) :-
   A=B.
clauses([A|B],C,D) :-
   end_with_period(E,C,F),
   catch(read_term_from_chars(E,A),G,false),
   (  nonvar(G) ->
      write([G,E]),
      nl,
      writeq(E),
      nl,
      false
   ;  true
   ),
   (  functor(A,:-,1) ->
      A=..[H,I],
      (  functor(I,op,3) ->
         call(I)
      ;  (  functor(I,use_module,1) ->
            call(I)
         ;  true
         )
      )
   ;  true
   ),
   F=J,
   skip(J,K),
   !,
   K=L,
   clauses(B,L,D).
