% Source: https://stackoverflow.com/questions/8699518/what-is-code-in-prolog-can-find-two-person-who-has-same-generation

parent(chester,irvin).
parent(chester,clarence).
parent(chester,mildred).
parent(irvin,ron).
parent(irvin,ken).
parent(clarence,shirley).
parent(clarence,sharon).
parent(clarence,charlie).
parent(mildred,mary).


male(chester).
male(irvin).
male(clarence).
male(ron).
male(ken).
male(charlie).

female(mildred).
female(shirley).
female(sharon).
female(mary).



father(X,Y) :- parent(X,Y), male(X).

mother(X,Y) :- parent(X,Y), female(X).

grandparent(X,Y) :- parent(X,Z), parent(Z,Y).

paternalgrandfather(X,Y) :- father(X,Z), father(Z,Y).

sibling(X,Y) :- parent(Z,X), parent(Z,Y).

brothers(X,Y) :- sibling(X,Y),male(X),male(Y), \+ (X=Y).

person(X) :- male(X).
person(X) :- female(X).

sg(X, X) :- person(X).
sg(X, Y) :- parent(Xp, X), parent(Yp, Y), dif(X, Y), sg(Xp, Yp).
