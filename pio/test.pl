:- use_module(library(dcgs)).
:- use_module(pio1).

...@(S0,S) :-
    (  S \== [] -> representation_error(ending_nonterminal)
    ;  '$skip_max_list'(_, _, S0,S1),
       (  nonvar(S1) -> ...(S1,S)
       ;  '$unattributed_var'(S1) -> ...(S1,S)
       ;  freeze:get_atts(S1, +frozen(Goal)),
          nonvar(Goal),
          (Goal = _:reader(_,_,_,_) ; Goal = reader(_,_,_,_)) ->
          % freeze:put_atts(S1, -frozen(_))
          true % for JJ
       ;  ...(S1,S) % does this ever happen?
       )
    ).
