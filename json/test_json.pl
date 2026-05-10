:- use_module(library(dcgs)).
:- use_module(library(lists)).
:- use_module(library(format)).

json_to_list({}(J)) -->
        conjunction_to_list(J).

conjunction_to_list((A,B)) --> !,
        conjunction_to_list(A),
        conjunction_to_list(B).
conjunction_to_list(A0:B) -->
        { atom_chars(A, A0) },
        [A:B].
% conjunction_to_list(Single) -->
%         [Single].

json(J) :-
    J = {
          "firstName": "John",
          "lastName": "Smith",
          "isAlive": true,
          "age": 27,
          "address": {
            "streetAddress": "21 2nd Street",
            "city": "New York",
            "state": "NY",
            "postalCode": "10021-3100"
          },
          "phoneNumbers": [
            {
              "type": "home",
              "number": "212 555-1234"
            },
            {
              "type": "office",
              "number": "646 555-4567"
            }
          ],
          "children": [],
          "spouse": null
         }.

main(0) :-
    json(J),
    phrase(json_to_list(J), Ls),
    maplist(portray_clause, Ls).
main(1) :-
    json(J),
    phrase(json_to_list(J), Ls),
    %member("firstName":Name, Ls),
    member(firstName:Name, Ls),
    portray_clause(Name).
