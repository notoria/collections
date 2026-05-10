:- library("dcg").

format(Cs, _) -->
    { \+ ground(Cs) }, !,
    { throw(error(instantiation_error,format/2)) }.
format(_, As) -->
    { '$list_skip_max'(_, _, As0, As), variable(As) }, !,
    { throw(error(instantiation_error,format/2)) }.
format(Cs, As) -->
    { split(Cs, Css), length(As, N0), succ(N0, N), length(Css, N) },
    [].
