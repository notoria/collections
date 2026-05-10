:- library("avlt").
:- library("dcg").
:- library("list").


transition(X+(Y+Z), (X+Y)+Z).
transition(0+X, X).
transition(X+Y, Y+X).
transition(X+X, 2*X).
transition(X+Y, Z) :-
    '$integer_add'(X, Y, Z).
transition(X*(Y*Z), (X*Y)*Z).
transition(1*X, X).
transition(X*Y, Y*X).
transition(X*Y, Z) :-
    '$integer_mul'(X, Y, Z).


[0-[node(a,[])],1-[node(2,[])],2-[node(*,[0,1])],3-[node(/,[2,1])]].
[0-[node(a,[])],1-[node(2,[])],2-[node(*,[0,1]),node(<<,[0,4])],3-[node(/,[2,1])],4-[node(1,[])]].
[0-[node(a,[])],1-[node(2,[])],2-[node(*,[0,1]),node(<<,[0,4])],3-[node(/,[2,1]),node(*,[0,5])],4-[node(1,[])],5-[node(/,[1,1])].
[0-[node(a,[])],1-[node(2,[])],2-[node(*,[0,1]),node(<<,[0,4])],3-[node(/,[2,1]),node(*,[0,4])],4-[node(1,[]),node(/,[1,1])]].
[0-[node(a,[]),node(*,[0,4])],1-[node(2,[])],2-[node(*,[0,1]),node(<<,[0,4])],3-[node(/,[2,1]),node(*,[0,4])],4-[node(1,[]),node(/,[1,1])]].


[0-node(a,[]),1-node(2,[]),2-node(*,[0,1]),3-node(/,[2,1]),4-node(1,[]),5-node(<<,[0,4]),6-node(/,[1,1]),7-node(*,[0,6])].
[0-node(a,[]),1-node(2,[]),2-node(*,[0,1]),3-node(/,[2,1]),4-node(1,[]),5-node(<<,[0,4]),6-node(/,[1,1]),7-node(*,[0,6])].

[[a],[2],[a*2],[(a*2)/2]].
[[a],[2],[1],[a*2,a<<1],[(a*2)/2]].

[0-class([a]),1-class([2]),2-class([node(*,[0,1])]),
[0-[[a]]),1-[[2]]),2-[[[*|[0,1]]]]],
