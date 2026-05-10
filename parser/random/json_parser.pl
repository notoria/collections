:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).

% array --> "[]" | "[", elements, "]".
% % elements --> value | value, ",", elements.
% elements --> value | elements, ",", value.
% value --> "0" | "1" | array.
% goal --> value.

% goal_ --> value_.
% value_ --> number__ | array_.
% number__ --> "0" | "1".
% array_ --> open_.
% open_ --> close__ | elements_close_.
% elements_close_ --> elements_, close__.
% open__ --> "[".
% close__ --> "]".
% % elements_ --> value_ | value_, comma_, elements_.
% elements_ --> value_ | elements_, comma__, value_.
% comma__ --> ",".

goal_ --> value_.
value_ --> number__ | open_array_.
number__ --> "0" | "1".
open_array_ --> "[", (close__ | elements_cc_).
close__ --> "]".
elements_cc_ --> close__ | value2_.
value2_ --> ",", value_.
% elements_ --> value_ | value_, comma_, elements_.
% elements_ --> value_ | elements_, comma__, value_.
% comma__ --> ",".


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

parse(Cs, T) :-
    phrase(goal_start, [s(Cs, [])], [s([], [T])]).

% goal = * value $
goal_start -->
    number, !,
    value_number,
    accept.
goal_start -->
    open, !,
    array_open,
    value_array,
    accept.

% value = NUMBER *
value_number --> state(S0, S),
    {   s(Ls, [n(N)|Ts]) = S0,
        S = s(Ls, [N|Ts])
    }.

% value = array *
value_array --> state(S0, S),
    {   s(Ls, [a(A)|Ts]) = S0,
        S = s(Ls, [A|Ts])
    }.

% No more input and one element on the stack.
% goal = value * $
accept --> state(s([], [_])).

% array = "[" * "]"
array_open --> close, !, array_open_close.
% array = "[" * elements "]"
array_open -->
    number, !,
    value_number,
    elements_value,
    array_open_elements.
array_open -->
    open, !,
    array_open,
    value_array,
    elements_value,
    array_open_elements.

% array = "[" "]" *.
array_open_close --> state(s(Ls, Ts), s(Ls, [a([])|Ts])).

% elements = value *.
elements_value --> state(S0, S),
    {   s(Ls, [V|Ts]) = S0,
        S = s(Ls, [e([V|Vs], Vs)|Ts])
    }.

% elements = elements * "," value
array_open_elements --> comma, !, elements_elements_comma, array_open_elements.
% array = "[" elements * "]"
array_open_elements --> close, !, array_open_elements_close.

% elements = elements "," * value
elements_elements_comma -->
    number, !,
    value_number,
    elements_elements_comma_value.
elements_elements_comma -->
    open, !,
    array_open,
    array_value,
    elements_elements_comma_value.

% elements = elements "," value *
elements_elements_comma_value --> state(S0, S),
    {   s(Ls, [V, e(Vs0, Vs1)|Ts]) = S0,
        Vs1 = [V|Vs],
        S = s(Ls, [e(Vs0, Vs)|Ts])
    }.

% array = "[" elements "]" *
array_open_elements_close --> state(S0, S),
    {   s(Ls, [e(Vs, [])|Ts]) = S0,
        S = s(Ls, [a(Vs)|Ts])
    }.

number --> state(S0, S),
    {   s([L|Ls], Ts) = S0,
        member(L, "0123456789"), !,
        char_code(L, C),
        N is C - 0'0, % '
        S = s(Ls, [n(N)|Ts])
    }.

open --> state(s(['['|Ls], Ts), s(Ls, Ts)).
close --> state(s([']'|Ls], Ts), s(Ls, Ts)).
comma --> state(s([','|Ls], Ts), s(Ls, Ts)).

print --> state(s(Ls, Ts)), { format("~q ~q\n", [Ls, Ts]) }.
