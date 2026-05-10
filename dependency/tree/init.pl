:- include("dep").

:- op(1199, fx, attribute).
:- op(1199, fx, meta_predicate).

% /tmp/ordines init -t halt -g 'dep_test(graph1)' | dot -Kneato -Goverlap=prism -Tsvg > /tmp/graph.svg
