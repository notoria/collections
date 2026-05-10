:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(lists), [append/2, append/3, maplist/2, member/2]).

:- discontiguous(term1200/1).
:- discontiguous(lterm1200/1).
:- discontiguous(term1199/1).
:- discontiguous(lterm1199/1).
:- discontiguous(term500/1).
:- discontiguous(lterm500/1).
:- discontiguous(term499/1).
:- discontiguous(lterm499/1).
:- discontiguous(term200/1).
:- discontiguous(lterm200/1).
:- discontiguous(term0/1).
:- discontiguous(lterm0/1).

term1200(T) --> lterm1200(T).
lterm1200(T) --> term1199(T), !.
lterm1200(:-(T)) --> [name(":-")], term1199(T), !.
lterm1200(:-(T0, T1)) --> term1199(T0), [name(":-")], term1199(T1), !.

term1199(T) --> lterm1199(T).
lterm1199(T) --> term500(T).

term500(T) --> lterm500(T).
lterm500(T) --> term499(T), !.
lterm500(-(T0, T1)) --> lterm500(T0), [name("-")], term499(T1), !.

term499(T) --> lterm499(T).
lterm499(T) --> term200(T).

term200(T) --> lterm200(T), !.
term200(-(T)) --> [name("-")], term200(T), !.
lterm200(T) --> term0(T).

term0(T) --> [name(Cs)], { maplist(\=(Cs), ["-", ":-"]), atom_chars(T, Cs) }.
