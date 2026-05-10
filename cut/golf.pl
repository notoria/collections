b(_,[],E,E).
b(A,[B|C],D,E):-A=B,b(A,C,[B|D],E);b(B,C,D,E).
c(A,B):-A=[],B=0;A=[P|L],b(P,L,[],C),!,c(C,D),B is D+1.
