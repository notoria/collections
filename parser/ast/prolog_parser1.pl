state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

variable("_", CsVs, _, CsVs) :- !.
variable(Cs, CsVs, V, CsVs) :-
    member(Cs-V, CsVs), !.
variable(Cs, CsVs, V, [Cs-V|CsVs]).

accept --> state(s([end], [term(_, _)], _)).
reduce(term(0), LA) -->
    { Ts = [LA|_] },
    state(s(Ts, [integer(Cs)|Ss], CsVs), s(Ts, [term(1-0, N)|Ss], CsVs)),
    { number_chars(N, Cs) }.
reduce(term(1), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [integer(Cs), name("-")|Ss], CsVs),
        s(Ts, [term(1-0, N)|Ss], CsVs)
    ),
    { number_chars(N, [-|Cs]) }.
reduce(term(2), LA) -->
    { Ts = [LA|_] },
    state(s(Ts, [float_number(Cs)|Ss], CsVs), s(Ts, [term(1-0, N)|Ss], CsVs)),
    { number_chars(N, Cs) }.
reduce(term(3), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [float_number(Cs), name("-")|Ss], CsVs),
        s(Ts, [term(1-0, N)|Ss], CsVs)
    ),
    { number_chars(N, [-|Cs]) }.
reduce(term(4), LA) -->
    { Ts = [LA|_] },
    state(s(Ts, [variable(Cs)|Ss], CsVs0), s(Ts, [term(1-0, V)|Ss], CsVs)),
    { variable(Cs, CsVs0, V, CsVs) }.
reduce(term(5), LA) -->
    { Ts = [LA|_] },
    state(s(Ts, [atom(A)|Ss], CsVs), s(Ts, [term(1202-1201, A)|Ss], CsVs)),
    { once(current_op(_, _, A)) }.
reduce(term(6), LA) -->
    { Ts = [LA|_] },
    state(s(Ts, [atom(A)|Ss], CsVs), s(Ts, [term(1-0, A)|Ss], CsVs)),
    { \+ current_op(_, _, A) }.
reduce(term(7), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [close, arg_list(As, []), open_ct, atom(A)|Ss], CsVs),
        s(Ts, [term(1-0, T)|Ss], CsVs)
    ),
    { T =.. [A|As] }.
reduce(term(8), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [close, term(_-P, T), open|Ss], CsVs),
        s(Ts, [term(1-0, T)|Ss], CsVs)
    ),
    { P =< 1201 }.
reduce(term(9), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [close, term(_-P, T), open_ct|Ss], CsVs),
        s(Ts, [term(1-0, T)|Ss], CsVs)
    ),
    { P =< 1201 }.
reduce(term(10), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [close_list, items(T), open_list|Ss], CsVs),
        s(Ts, [term(1-0, T)|Ss], CsVs)
    ).
reduce(term(11), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [close_curly, term(_, T), open_curly|Ss], CsVs),
        s(Ts, [term(1-0, {T})|Ss], CsVs)
    ).
reduce(term(12), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [term(_-P1, T1), op(P, xfy, Op), term(_-P0, T0)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { P0 < P, P1 =< P, T =.. [Op, T0, T1], L is P + 1 }.
reduce(term(13), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [term(_-P0, T0), op(P, fy, Op)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { P0 =< P, T =.. [Op, T0], L is P + 1 }.
reduce(term(14), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [term(_-P1, T1), op(P, xfx, Op), term(_-P0, T0)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { P0 < P, P1 < P, T =.. [Op, T0, T1], L = P }.
reduce(term(15), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [term(_-P1, T1), op(P, yfx, Op), term(L0-_, T0)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { L0 =< P, P1 < P, T =.. [Op, T0, T1], L = P }.
reduce(term(16), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [op(P, yf, Op), term(_-P0, T0)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { P0 =< P, T =.. [Op, T0], L = P }.
reduce(term(17), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [op(P, xf, Op), term(_-P0, T0)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { P0 < P, T =.. [Op, T0], L = P }.
reduce(term(18), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [term(_-P0, T0), op(P, fx, Op)|Ss], CsVs),
        s(Ts, [term(L-P, T)|Ss], CsVs)
    ),
    { P0 < P, T =.. [Op, T0], L = P }.

reduce(op(xfy), LA) -->
    { Ts = [LA|_] },
    state(s(Ts, [comma|Ss], CsVs), s(Ts, [op(1000, xfy, ',')|Ss], CsVs)).
reduce(op(S), LA) -->
    { member(S, [xfy, xfx, yfx, xf, yf]) },
    { Ts = [LA|_] },
    state(s(Ts, [atom(A)|Ss], CsVs), s(Ts, [op(P, S, A)|Ss], CsVs)),
    { current_op(P, S, A) }.
reduce(op(S), LA) -->
    { member(S, [fx, fy]) },
    { Ts = [LA|_] },
    state(s(Ts, [atom(A)|Ss], CsVs), s(Ts, [op(P, S, A)|Ss], CsVs)),
    { current_op(P, S, A), LA \= open_ct }.

reduce(atom(0), LA) -->
    { Ts = [LA|_] },
    state(s(Ts, [name(Cs)|Ss], CsVs), s(Ts, [atom(A)|Ss], CsVs)),
    { atom_chars(A, Cs) }.
reduce(atom(1), LA) -->
    { Ts = [LA|_] },
    state(s(Ts, [close_list, open_list|Ss], CsVs), s(Ts, [atom([])|Ss], CsVs)).
reduce(atom(2), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [close_curly, open_curly|Ss], CsVs),
        s(Ts, [atom({})|Ss], CsVs)
    ).

reduce(arg_list(0), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [arg(T), comma, arg_list(As0, [T|As])|Ss], CsVs),
        s(Ts, [arg_list(As0, As)|Ss], CsVs)
    ).
reduce(arg_list(1), LA) -->
    { Ts = [LA|_] },
    state(s(Ts, [arg(T)|Ss], CsVs), s(Ts, [arg_list([T|As], As)|Ss], CsVs)).

reduce(arg(0), LA) -->
    { Ts = [LA|_] },
    state(s(Ts, [atom(A)|Ss], CsVs), s(Ts, [arg(A)|Ss], CsVs)),
    { once(current_op(_, _, A)) }.
reduce(arg(1), LA) -->
    { Ts = [LA|_] },
    state(s(Ts, [term(_-P, T)|Ss], CsVs), s(Ts, [arg(T)|Ss], CsVs)),
    { P < 1000 }.

reduce(items(0), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [items(Is), comma, arg(T)|Ss], CsVs),
        s(Ts, [items([T|Is])|Ss], CsVs)
    ).
reduce(items(1), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [arg(T1), ht_sep, arg(T0)|Ss], CsVs),
        s(Ts, [items([T0, T1])|Ss], CsVs)
    ).
reduce(items(2), LA) -->
    { Ts = [LA|_] },
    state(
        s(Ts, [arg(T)|Ss], CsVs),
        s(Ts, [items([T])|Ss], CsVs)
    ).

shift(T) --> state(s([T|Ts], Ss, CsVs), s(Ts, [T|Ss], CsVs)).

print --> state(s(Ts, Ss, CsVs)), { format("~q ~q ~q\n", [Ts, Ss, CsVs]) }.

parser(Cs, Ts, S, T) :-
    phrase(lexer:read_term(Ts), Cs),
    phrase(s0, [s(Ts, [], [])], [S]),
    s(_, [term(_, T)], _) = S.

s0 --> s0(end), print, accept.

% s0(LA) --> shift(integer(_)), reduce(term(0), LA).
% s0(LA) --> shift(name("-")), shift(integer(_)), reduce(term(1), LA).
% s0(LA) --> shift(float_number(_)), reduce(term(2), LA).
% s0(LA) --> shift(name("-")), shift(float_number(_)), reduce(term(3), LA).
% s0(LA) --> shift(variable(_)), reduce(term(4), LA).

% Term.
s0(LA) --> shift(integer(_)), s_term_integer(LA).
s0(LA) --> shift(float_number(_)), s_term_float_number(LA).
s0(LA) --> shift(name(_)), sinf(LA).
s0(LA) --> shift(variable(_)), s_term_variable(LA).
s0(LA) --> shift(open), s0(close), shift(close), s_term_open_close(LA).
s0(LA) --> shift(open_ct), s0(close), shift(close), s_term_open_ct_close(LA).
s0(LA) --> shift(open_list), s_term_open_list(LA).
s0(LA) --> shift(open_curly), s_term_open_curly(LA).


% atom --> [name(_)], @|[LA].
s1(LA) --> reduce(21, LA).

% term --> atom, @|[LA].
s2(LA) --> reduce(6, LA).
% term --> atom, @, [open_ct], arg_list, [close]|[LA].
s2(LA) --> shift(open_ct), s3(close), reduce(7, LA).

% arg --> @, [name(_)]|[LA].
s3(LA) --> shift(name(_)), s4(LA). % name token is an operator.
% arg --> @, term|[LA].
s3(LA) --> s0(LA).

% term --> [integer(_)], @|[LA].
s_term_integer(LA) --> reduce(term(0), LA).

% term --> [float_number(_)], @|[LA].
s_term_float_number(LA) --> reduce(term(2), LA).

% term --> [open_ct], term, [close], @|[LA].
s_term_open_ct_close(LA) --> reduce(term(8), LA).

% term --> [open], term, [close], @|[LA].
s_term_open_close(LA) --> reduce(term(9), LA).

% atom --> [open_list], @, [close_list]|[LA].
s_term_open_list(LA) --> shift(close_list), s_atom_open_close_list(LA).
% s23(LA) -->
%     {   member(
%             Token,
%             [
%                 integer(_), float_number(_), name(_), variable(_),
%                 open, open_ct, open_list, open_curly
%             ]
%         )
%     },
%     shift(Token), ... .
% TODO: Expand this to avoid backtracking.
s_term_open_list(LA) --> shift(name(_)), s_arg_op(LA).
% term --> [open_list], @, items, [close_list]|[LA].
s_term_open_list(LA) --> s0(close_list), shift(close_list), s_term_open_list_items_close_list(LA).

% atom --> [open_list], [close_list], @|[LA].
s_atom_open_close_list(LA) --> reduce(atom(1), LA).

% atom --> [open_curly], [close_curly], @|[LA].
s_atom_open_close_curly(LA) --> reduce(atom(2), LA).

% arg --> atom, @|[LA]. %% The atom is an operator.
s23_1(LA) --> reduce(atom(0), LA), state(s(_, [atom(A)|_], _)),
    { once(current_op(_, _, A)) }.

s_arg(LA) --> shift(name(_)), s_arg_op(LA).
s_arg(LA) --> s0(LA), s_arg_term(LA).

% arg --> atom, @|[LA]. %% The atom is an operator.
s_arg_op(LA) --> reduce(atom(0), LA), reduce(arg(0), LA).

% arg --> term, @|[LA]. %% The term with priority strictly less than 1000.
s_arg_term(LA) --> reduce(arg(1), LA).

s_term_open_list_items_close_list(LA) --> reduce(term(_), LA).


% Arg.
s_arg(LAs) --> shift(integer(_)), s_term_integer(LA).
s_arg(LAs) --> shift(float_number(_)), s_term_float_number(LA).
s_arg(LAs) --> shift(name(_)), s_inf(LA).
s_arg(LAs) --> shift(variable(_)), s_term_variable(LA).
s_arg(LAs) --> shift(open), s0(close), shift(close), s_term_open_close(LA).
s_arg(LAs) --> shift(open_ct), s0(close), shift(close), s_term_open_ct_close(LA).
s_arg(LAs) --> shift(open_list), s_term_open_list(LA).
s_arg(LAs) --> shift(open_curly), s_term_open_curly(LA).

s_inf(LAs) --> state(_, [name("-")|_], _), shift(integer(_)), reduce(term(1), LAs).
s_inf(LAs) --> state(_, [name("-")|_], _), shift(float_number(_)), reduce(term(3), LAs).
s_inf(LAs) --> s_atom(LAs), s_term_atom(LAs).

% arg --> atom, @|LAs. % Atom is a operator.
s_arg_atom(LAs) --> reduce(arg(0), LAs).
% term --> atom, @|LAs. % Atom is not a operator.
s_arg_atom(LAs) --> reduce(term(6), LAs), reduce(arg(1), LAs).
% arg --> @, term|LAs.
% term --> atom, @, [open_ct], arg_list, [close]|LAs.
s_arg_atom(LAs) --> shift(open_ct), s_arg_list([close]), s_term_arg_list(LAs).

s_arg_list(LAs) --> s_arg(LAs), s_arg_list_0(LAs).
% arg_list --> arg|LAs.
s_arg_list_0(LAs) --> reduce(arg_list(0), LAs).
% arg_list --> arg_list,|LAs.
s_arg_list_0(LAs) --> shift(comma), reduce(arg_list(0), LAs).

/*
let can_reduce = |tokens: &[Token]| -> bool {
    match tokens[0] {
        Some(token) => match token {
            Token::Comma | Token::Close => Ok(()),
            token => Err(parser::Error::WrongToken(vec![TokenType::Comma, TokenType::Close], token.clone()))
        }
    }
};
*/
