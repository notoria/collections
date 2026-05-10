:- use_module(library(debug)).
:- use_module(library(dif)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(reif)).
:- use_module('ast/lexer').


state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

last([L0|Ls], L) :-
    last_(Ls, L0, L).

last_([], L, L).
last_([L0|Ls], _, L) :-
    last_(Ls, L0, L).

tail([], T, T).
tail([L|Ls], [L|Ms], T) :-
    tail(Ls, Ms, T).


ex_specifier(specifier(Fix)) :- specifier(Fix).
ex_specifier(delimiter).
ex_specifier(term).
ex_specifier(lterm).
ex_specifier(neg_sign).

specifier(xfx).
specifier(xfy).
specifier(yfx).
specifier(xf).
specifier(yf).
specifier(fx).
specifier(fy).

class(prefix).
class(infix).
class(postfix).

specifier_class(xfx, infix).
specifier_class(xfy, infix).
specifier_class(yfx, infix).
specifier_class(xf, postfix).
specifier_class(yf, postfix).
specifier_class(fx, prefix).
specifier_class(fy, prefix).

constant(atom(_)).
%constant(char(_)).
constant(emptylist).
constant(integer(_)).
constant(rational(_)).
constant(float(_)).
constant(string(_)).

term(atomic(_)).
term(variable(_)).
term(compound(_)).

atomic(number(_)).
atomic(atom(_)).

variable(anonymous).
variable(named(_)).

compound([atom(_), open_ct|[_|[close]]]).

token(name(_)). % atom
token(variable(_)). % anonymous_variable, named_variable
token(integer(_)).
token(float_number(_)).
token(double_quoted_list(_)).
token(open).
token(open_ct).
token(close).
token(open_list).
token(close_list).
token(open_curly).
token(close_curly).
token(ht_sep).
token(comma).

token_type(term(_)).
token_type(open).
token_type(open_ct).
token_type(open_list).
token_type(open_curly).
token_type(head_tail_separator).
token_type(comma).
token_type(close).
token_type(close_list).
token_type(close_curly).
token_type(end).

token_desc(_).

% ---- Parser

create_parser_state(Tokens, s(Tokens, OpTable, [])) :-
    OpTable = [
        op(1200, xfx, atom(":-")),
        op(1200, fx, atom(":-")),
        op(1200, fx, atom("?-")),
        op(1000, xfy, comma)
    ].

parser --> state(s("", _, _)).
parser --> state(s(Cs, _, _)),
    { phrase(layout_text_sequence, [s(Cs, [])], [s("", _)]) }.
parser --> directive_term, !, parser.
parser --> clause_term, parser.

directive_term --> state(S0, S),
    {   S0 = s(Cs0, OpTable, Atss),
        phrase(read_term, [s(Cs0, [])], [s(Cs, [end, RevTerms])]),
        reverse(RevTerms, [name(":-")|Terms]),
        S = s(Cs, OpTable, [dt([name(":-")|Terms], 1201)|Atss])
    }.

clause_term --> state(S0, S),
    {   S0 = s(Cs0, OpTable, Atss),
        phrase(read_term, [s(Cs0, [])], [s(Cs, [end, RevTerms])]),
        reverse(RevTerms, Terms),
        S = s(Cs, OpTable, [ct(Terms, 1201)|Atss])
    }.

% -- Numbers
term --> state(S0, S),
    {   S0 = s([integer(N)|Tokens], OpTable, Terms),
        S = s(Tokens, OpTable, [term(number(N), 0)|Terms])
    }.
term --> state(S0, S),
    {   S0 = s([float_number(N)|Tokens], OpTable, Terms),
        S = s(Tokens, OpTable, [term(number(N), 0)|Terms])
    }.
term --> state(S0, S),
    {   S0 = s([name("-"), integer(N0)|Tokens], OpTable, Terms), !,  % Commit
        append("-", N0, N),
        S = s(Tokens, OpTable, [term(number(N), 0)|Terms])
    }.
term --> state(S0, S),
    {   S0 = s([name("-"), float_number(N0)|Tokens], OpTable, Terms), !,  % Commit
        append("-", N0, N),
        S = s(Tokens, OpTable, OpTable, [term(number(N), 0)|Terms])
    }.

% -- Atoms
term --> state(S0, S),
    { format("atom ", []) },
    {   S0 = s(Tokens0, OpTable, Terms),
        phrase(atom(A), Tokens0, Tokens),
        (   member(op(_, _, atom(A)), OpTable) ->
            P = 1201
        ;   P = 0
        ),
        format("OK\n", []),
        S = s(Tokens, OpTable, [term(atom(A), P)|Terms])
    }.

/*
term --> state(S0, S),
    {   S0 = s([name(A)|Tokens], Terms),
        (   member(op(A, B, atom(A)), Ops) ->
            S = s(Tokens, [term(atom(A), 1201)|Terms])
        ;   S = s(Tokens, [term(atom(A), 0)|Terms])
        )
    }.

term --> state(S0, S),
    {   S0 = s([open_list, close_list|Tokens], Terms),
        S = s(Tokens, [term(emptylist, 0)|Terms])
    }.

term --> state(S0, S),
    {   S0 = s([open_curly, close_curly|Tokens], Terms),
        S = s(Tokens, [term(emptycurly, 0)|Terms])
    }.
% */

% -- Variables
term --> state(S0, S),
    { format("variable ", []) },
    {   S0 = s([variable(V)|Tokens], OpTable, Terms),
        format("OK\n", []),
        S = s(Tokens, OpTable, [term(variable(V), 0)|Terms])
    }.

% -- Compound terms
term --> state(S0, S),
    { format("compound ", []) },
    {   S0 = s([open_ct|Tokens0], OpTable, [term(atom(A), _)|Terms]),
        format("OK\n", []),
        % phrase(([open_ct], arg_list(As), [close]), Tokens0, Tokens),
        phrase(arg_list, [s(Tokens0, OpTable, [])],
            [s([close|Tokens], OpTable, RevTerms1)]),
        reverse(RevTerms1, Terms1),
        S = s(Tokens, OpTable, [term(compound(atom(A), Terms1), 0)|Terms])
    }.


term --> state(S0, S),
    {   S0 = s(Tokens0, OpTable, Terms),
        false,
        phrase(([open_list], items(Is), [close_list]), Tokens0, Tokens),
        S = s(Token, OpTable, [list(Is)|Terms])
    }.

term --> state(S0, S),
    {   S0 = s(Tokens0, OpTable, Terms),
        false,
        phrase(([open_curly], items(Is), [close_curly]), Tokens0, Tokens),
        S = s(Token, OpTable, [curly(Is)|Terms])
    }.

% term --> [open_list], items(_), [close_list].
% term --> [open_curly], term, [close_curly].

terms --> term, terms.
terms --> state(_).
terms --> state(_, _).

arg_list --> state(s([close|_], _, _)).
arg_list --> state(S0, S),
    { format("arg_list ", []) },
    {   S0 = s(Tokens0, OpTable, Terms0),
        $phrase(terms, [s(Tokens0, OpTable, [])],
            [s(Tokens1, OpTable, Terms1)]),
        format("OK\n", []),
        (   Tokens1 = [comma|Tokens] -> true
        ;   Tokens = Tokens1
        %   Message?
        ),
        S = s(Tokens, OpTable, [term(Terms1, 999)|Terms0])
    },
    arg_list.
arg_list --> [A, comma], arg_list(As).

items([A, emptylist]) --> [A].
items([A0, A1]) --> [A0, ht_sep, A1].
items([A|As]) --> [A, comma], items(As).

atom(A) --> [name(A)].
atom([]) --> [open_list, close_list].
atom({}) --> [open_curly, close_curly].

% -- Test
% ?- phrase(terms, [s([name("a"),open_ct,name("b"), open_ct, name("c"), close ,close], [op(1200, fx, atom(":-"))], [])], [S]).
