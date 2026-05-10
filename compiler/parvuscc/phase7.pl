:- library("dcg").
:- library("list").
:- include("token").
% :- include("parser").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    5.1.1 Translation phase 7
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% White-space characters separating tokens are no longer significant. Each
% preprocessing token is converted into a token. The resulting tokens are
% syntactically and semantically analyzed and translated as a translation unit.

phase7(Ts0, Ts) :-
    phrase(phase7(Ts0), Ts).

phase7(Ts) -->
    { \+ ground(Ts) }, !,
    { throw(error(instantiation_error,phase7//1)) }.
phase7(Ts) -->
    phase7_(Ts).


% 6.7.9
initializer(A) -->
    assignment(A).
initializer(A) -->
    [token(punctuator,"{")],
    initializer_list(Is),
    [token(punctuator,"}")].

initializer_list([]) --> [].
initializer_list([I|Is]) -->
    designation(Ds), initializer(I), initializer_list(Is).

designation([D|Ds]) --> map(designator, [D|Ds]), [token(punctuator,"=")].

designator(E) -->
    [token(punctuator,"[")],
    constant(E),
    [token(punctuator,"]")].
designator(field(Cs)) -->
    [token(punctuator,".")],
    [token(identifier,Cs)].


% 6.5.1
primary(identifier(ID)) -->
    [token(identifier,ID)].
primary(constant(C)) -->
    [token(constant,C)].
primary(string(Cs)) -->
    [token(string,Cs)].
primary(expression(E)) -->
    [token(punctuator,"(")], expression(E), [token(punctuator,")")].

% 6.5.2
postfix(E) -->
    primary(E).
postfix(index(E0,E)) -->
    postfix(E0), [token(punctuator,"[")], expression(E), [token(punctuator,"]")].
postfix(call(E,[A|As])) -->
    postfix(E),
    [token(punctuator,"(")],
    argument(A), map(argument_, As),
    [token(punctuator,")")].


% 6.5.1
primary(identifier(ID)) -->
    identifier(ID).
primary(constant(C)) -->
    constant(C).
primary(string(Cs)) -->
    string(Cs).
primary(expression(E)) -->
    [token(punctuator,"(")], expression(E), [token(punctuator,")")].

% 6.5.2
postfix(E) -->
    primary(E).
postfix(index(E0,E)) -->
    postfix(E0), [token(punctuator,"[")], expression(E), [token(punctuator,"]")].
postfix(call(E,[A|As])) -->
    postfix(E),
    [token(punctuator,"(")],
    argument(A), map(argument_, As),
    [token(punctuator,")")].
postfix(path(E0,identifier(ID)) -->
    postfix(E0), [token(punctuator,".")], identifier(ID).
postfix(path(derefence(E0),identifier(ID)) -->
    postfix(E0), [token(punctuator,".")], identifier(ID).
postfix(E=E+1) -->
    postfix(E), [token(punctuator,"++")].
postfix(E=E-1) -->
    postfix(E), [token(punctuator,"--")].
postfix(structure(T, [I|Is])) -->
    [token(punctuator,"(")],
    type(T),
    [token(punctuator,")")],
    [token(punctuator,"{")],
    initializer(I),
    map(initializer_, Is),
    [token(punctuator,"}")].

argument_(A) --> [token(punctuator,",")], argument(A).

argument(A) --> assignment(A).

% 6.5.3
unary(E) -->
    postfix(E).
unary(E) -->
    [token(punctuator,"++")],
    unary(E).
unary(E) -->
    [token(punctuator,"--")],
    unary(E).
unary(E) -->
    unary_operator(_),
    cast(_).
unary(size_of(E)) -->
    [token(identifier,"sizeof")],
    unary(E).
unary(size_of(E)) -->
    [token(identifier,"sizeof")],
    [token(punctuator,"(")],
    type(T),
    [token(punctuator,")")].
