:- use_module(library(debug)).
:- use_module('dep').
%:- use_module('bad_dep').
%:- use_module('/tmp/new_clpz11').
% :- use_module(library(atts)).
:- use_module(library(dcgs)).
% :- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

% run: scryer-prolog -g 'dep:dot_clpz11' -t halt init | tail -n+3 > /tmp/digraph.gv; dot -Tsvg /tmp/digraph.gv > /tmp/graph.svg
