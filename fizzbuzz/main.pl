:- use_module(library(clpz)).
% Clean representation: https://www.metalevel.at/prolog/data

fizzbuzz(N, Msg) :-
    N in inf..sup,
    R1 #= N mod 15,
    if_(R1 = 0,
        Msg = 'FizzBuzz',
        (   R2 #= mod(N, 5),
            if_(R2 = 0,
                Msg = 'Buzz',
                (   R3 #= mod(N, 3),
                    if_(R3 = 0, Msg = 'Fizz',
                        Msg = num(N)
                    )
                )
            )
        )
    ).

fizzbuzz_(N, Msg) :-
    mod(N, 15) #= 0,
    Msg = 'FizzBuzz'.
fizzbuzz_(N, Msg) :-
    mod(N, 3) #> 0,
    mod(N, 5) #= 0,
    Msg = 'Buzz'.
fizzbuzz_(N, Msg) :-
    mod(N, 5) #> 0,
    mod(N, 3) #= 0,
    Msg = 'Fizz'.
fizzbuzz_(N, num(N)) :-
    mod(N, 3) #> 0,
    mod(N, 5) #> 0,
    mod(N, 15) #> 0.
