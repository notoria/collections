% https://en.wikipedia.org/wiki/LR_parser#Conflicts_in_the_constructed_tables

% LR(0)
/*
    S --> E$
    E --> 1 E
    E --> 1
*/

/* s0
    S --> .E$
    E --> .1 E
    E --> .1
*/

/* s1
    S --> E.$
*/

/* s2
    E --> 1. E
    E --> 1.
    E --> .1 E
    E --> .1
*/


% LR(1)
/*
    S --> E$
    E --> 1 E
    E --> 1
*/

/* s0
    S --> .E$, $
    S --> .E$, 1

    E --> .1 E, $
    E --> .1 E, 1
    E --> .1, $
    E --> .1, 1
*/

/* s1
    S --> E.$,
*/

/* s2
    E --> 1. E
    E --> 1.
    E --> .1 E
    E --> .1
*/
