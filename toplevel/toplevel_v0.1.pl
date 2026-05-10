:- use_module(library(debug)).
:- use_module(library(charsio)).
:- use_module(library(dcgs)).
:- use_module(library(dif)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(reif)).

list_last([L0|Ls], L) :-
    list_last(Ls, L0, L).

list_last([], L, L).
list_last([L0|Ls], _, L) :-
    list_last(Ls, L0, L).

generate_names([], _, _, VNs, VNs).
generate_names([V|Vs0], I0, Eqs0, VNs0, VNs) :-
    charsio:fabricate_var_name(fabricated, N, I0),
    (   ( member(N = _, VNs0) ; member(N = _, Eqs0) ) ->
        Vs = [V|Vs0],
        VNs1 = VNs0
    ;   Vs = Vs0,
        VNs1 = [N = V|VNs0]
    ),
    I is I0 + 1,
    generate_names(Vs, I, Eqs0, VNs1, VNs).

variable_name([N = V|VNs], Name = Var) :-
    (   Var == V ->
        Name = N
    ;   variable_name(VNs, Name = Var)
    ).

spec_arity(fx, 1).
spec_arity(fy, 1).
spec_arity(xf, 1).
spec_arity(yf, 1).
spec_arity(xfx, 2).
spec_arity(xfy, 2).
spec_arity(yfx, 2).

print(Term, Settings) -->
    /*
    { term_variables(Term, Vs) },
    (   { Vs \= [], select(variable_names(Eqs0), Settings0, Settings1) } ->
        { term_variables(Eqs0, VNs0),
          setof(V, (member(V, Vs), \+ eq_member(V, VNs0)), AVs),
          generate_names(AVs, 0, Eqs0, Eqs),
          Settings = [variable_names(Eqs)|Settings1]
        }
    ;   { generate_names(Vs, 0, [], Eqs),
          Settings = [variable_names(Eqs)|Settings0]
        }
    ),
    % */
    print_(Term, Settings).

print_(Var, Settings) -->
    { var(Var) }, !,
    % { format("Variable: ~q\n", [Settings]) },
    (   { member(variable_names(Eqs), Settings) } ->
        (   { variable_name(Eqs, Name = Var) } ->
            format_("~a", [Name])
        % ;   { true } -> format_("Za", [])
        ;   { throw(error(instantiation_error, print_//2)) }
        )
    % ;   { true } -> format_("Zb", [])
    ;   { throw(error(instantiation_error, print_//2)) }
    ).
print_(Number, _Settings) -->
    { integer(Number) ; float(Number) ; rational(Number) }, !,
    % { format("Number: ~q ~q\n", [Number, _Settings]) },
    { number_chars(Number, Cs) },
    Cs.
print_(Atom, _Settings) -->
    { atom(Atom) }, !,
    % { format("Atom: ~q ~q\n", [Atom, _Settings]) },
    { atom_chars(Atom, Cs) },
    (   { member(Atom, [!, ;, [], {}]) } ->
        Cs
    ;   { Atom == (\) } -> % Not nice.
        "\\"
    ;   { member(Atom, [.]) } ->
        "'.'"
    ;   { [C|_] = Cs, char_type(C, numeric) } ->
        "'", print_quoted(Cs), "'"
    ;   { member(C, Cs), char_type(C, meta), C \= (\) } ->
        "'", print_quoted(Cs), "'"
    ;   { member(C, Cs), member(T, [solo, whitespace]), char_type(C, T) } ->
        "'", print_quoted(Cs), "'"
    ;   { setof(
            T,
            C^(member(C, Cs), member(T, [alnum, graphic]), char_type(C, T)),
            Ts
          ),
          length(Ts, N),
          N > 1 } ->
        "'", print_quoted(Cs), "'"
    ;   Cs
    ).
print_(Compound, Settings) -->
    { Compound =.. [F|Args] }, !,
    % { format("Compound: ~q ~q\n", [Compound, Settings]) },
    { length(Args, N) },
    (   { N =:= 1, current_op(P, Spec, F), member(Spec, [fx, fy, xf, yf]) } ->
        { [A] = Args, ( nonvar(A), functor(A, F1, N1) -> true ; true ) },
        (   { member(Spec, [fx, fy]) } ->
            (   { number(A), F == (-) } ->
                print_(F, Settings), " (", print_(A, Settings), ")"
            ;   { atom(A), current_op(_, _, F1) } ->
                print_(F, Settings), " (", print_(A, Settings), ")"
            ;   { compound(A), % N > 0,
                  N1 >= 1, N1 =< 2,
                  current_op(P1, S1, F1),
                  spec_arity(S1, N1),
                  ( Spec = fy, P < P1 -> true
                  ; Spec = fx, P =< P1
                  ) } ->
                print_(F, Settings), " (", print_(A, Settings), ")"
            ;   print_(F, Settings), " ", print_(A, Settings)
            )
        ;   { member(Spec, [xf, yf]) } ->
            (   { atom(A), current_op(_, _, F1) } ->
                "(", print_(A, Settings), ") ", print_(F, Settings)
            ;   { compound(A),
                  N1 >= 1, N1 =< 2,
                  current_op(P1, S1, F1),
                  spec_arity(S1, N1),
                  ( Spec = yf, P < P1 -> true
                  ; Spec = xf, P =< P1
                  ) } ->
                "(", print_(A, Settings), ") ", print_(F, Settings)
            ;   print_(A, Settings), " ", print_(F, Settings)
            )
        )
    ;   { N =:= 2, current_op(P, Spec, F), member(Spec, [xfx, xfy, yfx]) } ->
        (   { [A, B] = Args,
              ( nonvar(A), functor(A, F1, N1) -> true ; true),
              ( nonvar(B), functor(B, F2, N2) -> true ; true) },
            (   { atom(A), current_op(_, _, F1) } ->
                "(", print_(A, Settings), ")"
            ;   { compound(A),
                  N1 >= 1, N1 =< 2,
                  current_op(P1, S1, F1),
                  spec_arity(S1, N1),
                  ( Spec = yfx, P < P1 ->
                    true
                  ; ( Spec = xfx -> true ; Spec = xfy ), P =< P1
                  ) } ->
                "(", print_(A, Settings), ")"
            ;   print_(A, Settings)
            ),
            (   { F = (',') } ->
                ","
            ;   " ", print_(F, Settings)
            ),
            " ",
            (   { atom(B), current_op(_, _, F2) } ->
                "(", print_(B, Settings), ")"
            ;   { compound(B),
                  N2 >= 1, N2 =< 2,
                  current_op(P2, S2, F2),
                  spec_arity(S2, N2),
                  ( Spec = xfy, P < P2 ->
                    true
                  ; ( Spec = xfx -> true ; Spec = yfx ), P =< P2
                  ) } ->
                "(", print_(B, Settings), ")"
            ;   print_(B, Settings)
            )
        )
    ;   { F = '.', N =:= 2 } ->
        "[", print_list(Compound, Settings), "]"
    ;   { F = '{}', N =:= 1 } ->
        "{", print_list(Args, Settings), "}"
    ;   print_(F, Settings), "(", print_args(Args, Settings), ")"
    ).

print_quoted([]) --> [].
print_quoted([C|Cs]) --> [C],
    (   { C = '''' } ->
        "'"
    ;   { C = (\) } ->
        "\\"
    ;   []
    ),
    print_quoted(Cs).

print_args([A|As], Settings) --> print_args(As, A, Settings).

print_args([], A0, Settings) -->
    (   { nonvar(A0),
          functor(A0, F, N),
          N >= 1, N =< 2,
          current_op(Pri, S, F),
          spec_arity(S, N),
          Pri > 1000 } ->
        "(", print_(A0, Settings), ")"
    ;   print_(A0, Settings)
    ).
print_args([A1|As], A0, Settings) -->
    (   { nonvar(A0),
          functor(A0, F, N),
          N >= 1, N =< 2,
          current_op(Pri, S, F),
          spec_arity(S, N),
          Pri > 1000 } ->
        "(", print_(A0, Settings), ")"
    ;   print_(A0, Settings)
    ),
    ", ", print_args(As, A1, Settings).

print_list(List, Settings) -->
    (   { [L0|Ls] = List } ->
        (   { nonvar(L0),
              functor(L0, F, N),
              N >= 1, N =< 2,
              current_op(Pri, S, F),
              spec_arity(S, N),
              Pri > 1000 } ->
            (   { var(Ls) } ->
                "(", print_(L0, Settings), ")", "|", print_(Ls, Settings)
            ;   { Ls = [] } ->
                "(", print_(L0, Settings), ")"
            ;   { Ls = [_|_] } ->
                "(", print_(L0, Settings), ")", ", ", print_list(Ls, Settings)
            ;   "(", print_(L0, Settings), ")", "|", print_(Ls, Settings)
            )
        ;   { var(Ls) } ->
            print_(L0, Settings), "|", print_(Ls, Settings)
        ;   { Ls = [] } ->
            print_(L0, Settings)
        ;   { Ls = [_|_] } ->
            print_(L0, Settings), ", ", print_list(Ls, Settings)
        ;   print_(L0, Settings), "|", print_(Ls, Settings)
        )
    ;   { [] = List } ->
        print_(List, Settings)
    ;   { throw(error(is_not_list(List), print_list//2)) }
    ).

print_comma_seq(Term, Settings) -->
    (   { var(Term) } ->
        print_(Term, Settings)
    ;   { Term = (A, B) } ->
        print_(A, Settings), ", ", print_comma_seq(B, Settings)
    ;   print_(Term, Settings)
    ).

% Before goal's execution.
% After goal's execution.

eq_member(X, [Y|Ls]) :-
    (   Ls == [] ->
        X == Y
    ;   X == Y ->
        true
    ;   eq_member(X, Ls)
    ).

:- use_module(library(freeze)).
:- use_module(library(atts)).

:- dynamic(succeed/1).

toplevel :-
    repeat,
    % /*
    (   succeed(T),
        retract(succeed(T)),
        false
    ;   assertz(succeed(never))
    ),
    % */
    read_term(G, [variable_names(Eqs0), variables(AllInitVs)]),
    (   G = end_of_file ->
        halt
    ;   true
    ),
    % /*
    (   true
    ;   succeed(never), \+ succeed(once),
        format("false.\n", [])
    ),
    % */
    output(G, Eqs0, AllInitVs, Os),
    format("~s\n", [Os]),
    false.

output(G, Eqs0, AllInitVs, Os) :-
    % term_variables(G, Vs0),
    Vs0 = AllInitVs,
    term_variables(Eqs0, Vs1), % Must show it, except repetitive unified vars.
    tfilter(not_in(Vs1), AllInitVs, AnonVs),
    % call(G),
    call_residue_vars(G, ResVs0),
    % format("~q\n", [q(ResVs0)]),
    % /*
    (   \+ succeed(once) ->
        retract(succeed(never)),
        assertz(succeed(once))
    ;   true
    ),
    % */
    term_variables(G, Vs2),
    charsio:extend_var_list_(Vs2, 0, Eqs0, Eqs1, fabricated),
    /*
    (   setof(V, (member(V, Vs0), \+ eq_member(V, Vs1)), AVs0) ->
        % generate_names(AVs0, 0, Eqs0, [], Eqs1)
        % charsio:extend_var_list(AVs0, Eqs0, Eqs1, fabricated)
        charsio:extend_var_list_(AVs0, 0, Eqs0, Eqs1, fabricated)
    ;   Vs0 = [] ->
        Eqs1 = []
    ;   Eqs1 = []
    ),
    % */
    tfilter(not_in(AnonVs), ResVs0, ResVs1),
    '$term_attributed_variables'(ResVs1, AttrVs1),
    '$project_atts':project_attributes(ResVs1, AttrVs1),
    copy_term(AttrVs1, AttrVs1, AttrGs1),
    '$term_attributed_variables'(Eqs0, AttrVs0),
    '$project_atts':project_attributes(Vs0, AttrVs0),
    copy_term(AttrVs0, AttrVs0, AttrGs0),
    % append([AttrVs0, AttrVs1], AttrVs),
    % append([AttrGs0, AttrGs1], AttrGs),
    append([AttrGs1, AttrGs0], AttrGs),

    tfilter(nonvar, Eqs1, Eqs2), % Remove variables.
    tfilter(not_in(AnonVs), Eqs0, Eqs0_),
    reverse(Eqs0_, RevEqs0),
    seen(RevEqs0, [], Eqs5),
    % tfilter(nonvar, Eqs4, Eqs5), % Remove variables.
    append([Eqs5, Eqs2, AttrGs], Eqs),
    % format("~q\n", [r(Eqs3)]),
    append(Eqs0, Eqs1, AllEqs0),
    append(Vs2, ResVs0, Vs3),
    % charsio:extend_var_list_(Vs3, 0, AllEqs0, Eq3, fabricated),
    %/*
    (   setof(V,
            (   member(V, Vs3),
                member(Vs, [Vs0, Vs1]),
                \+ eq_member(V, Vs)
            ),
            AVs1
        ) ->
        generate_names(AVs1, 0, AllEqs0, [], Eqs3)
    ;   Vs2 = [] ->
        Eqs3 = []
    ;   Eqs3 = []
    ),
    % */
    append(AllEqs0, Eqs3, AllEqs),
    % phrase(print(G, [variable_names(Eqs)]), Cs),
    (   Eqs = [] ->
        phrase(format_("true.", []), Os)
    ;   phrase(print_args(Eqs, [variable_names(AllEqs)]), Cs),
        (   list_last(Cs, C), char_type(C, graphic) ->
            phrase(format_("~s .", [Cs]), Os)
        ;   phrase(format_("~s.", [Cs]), Os)
        )
    ).

nonvar(_ = V, true) :- nonvar(V), !.
nonvar(_, false).

not_in(Ls, L, T) :-
    (   eq_member(L, Ls) ->
        T = false
    ;   T = true
    ).

seen([], Eqs, Eqs).
seen([N = V|Eqs0], Eqs1, Eqs) :-
    (   var(V) ->
        term_variables(Eqs0, Vs),
        (   eq_member(V, Vs) ->
            Eqs2 = [N = V|Eqs1]
        ;   Eqs2 = Eqs1
        )
    ;   Eqs2 = [N = V|Eqs1]
    ),
    seen(Eqs0, Eqs2, Eqs).

p([_, _, _]).
p([_, A, B]) :- dif(A, B).

:- use_module(library(freeze)).

a :- freeze(_, false).

test_p :-
    Query = "p(Xs).",
    % read_term_from_chars(Query, G, [variable_names(Eqs0), variables(AllInitVs)]),
    read_term_from_chars(Query, G),
    term_variables(G, AllInitVs),
    AllInitVs = [V],
    Eqs0 = ['Xs' = V],
    output(G, Eqs0, AllInitVs, Os),
    (   Os = "Xs = [_A, _B, _C]."
    ;   Os = "Xs = [_A, _B, _C], dif : dif(_B, _C)."
    ).

test_a :-
    Query = "a.",
    % read_term_from_chars(Query, G, [variable_names(Eqs0), variables(AllInitVs)]),
    read_term_from_chars(Query, G),
    term_variables(G, AllInitVs),
    Eqs0 = [],
    output(G, Eqs0, AllInitVs, Os),
    Os = "freeze : freeze(_A, user : false).".

:- use_module(library(lambda)).

test_lambda :-
    Query = "Cs+\\ (Cs = [A,B,_,_], dif(A,B)).",
    % read_term_from_chars(Query, G, [variable_names(Eqs0), variables(AllInitVs)]),
    read_term_from_chars(Query, G),
    term_variables(G, AllInitVs),
    AllInitVs = [Cs, A, B|_],
    Eqs0 = ['Cs' = Cs, 'A' = A, 'B' = B],
    output(G, Eqs0, AllInitVs, Os),
    Os = "Cs = [_A, _B, _C, _D], dif : dif(_A, _B).".

toplevel1 :-
    $read_term(G, [variable_names(Eqs), singletons(_)]),
    $call(G),
    write_term(G, [variable_names(Eqs)]).
