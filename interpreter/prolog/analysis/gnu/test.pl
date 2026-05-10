:- set_prolog_flag(double_quotes, chars).
:- include('../test').

% GLOBALSZ=1000000 TRAILSZ=100000 gprolog --quiet --consult-file test_gnu --entry-goal 'test;halt' | sed -e 's/ //g' -e 's/>?/> ?/g' > /tmp/log_gnu.txt
