:- library("list").

get_chars(Si, Cs) :-
    '$stream_get'(char, Si, C), !,
    Cs = [C|Cs0],
    get_chars(Si, Cs0).
get_chars(_, []).

% Device Status Report
dsr(N, Es) :-
    stream_property(Si, alias(user_input)),
    stream_property(Se, alias(user_error)),
    '$stream_put'(byte, Se, 0x1b),
    '$stream_put'(byte, Se, 0x5b),
    '$stream_put'(char, Se, '6'),
    '$stream_put'(char, Se, 'n'),
    '$stream_flush'(Se),
    get_chars(Si, Es).
    %'$stream_get'(char, Si, _),
    %list_length(Es, N),
    %list_map('$stream_get'(char, Si), Es).

?- dsr(N, Es).
