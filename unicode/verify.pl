:- op( 450, xfx, ..).
:- library("format").
:- library("list").
:- library("is").
:- include("unicode").

set_count({I}, 1) :-
    integer(I).
set_count(I0..I1, C) :-
    C is I1-I0+1.

set_element({I}, I) :-
    integer(I).
set_element(I0..I1, I) :-
    integer_between(I0, I1, I).

% Good to read: https://en.wikipedia.org/wiki/Template:General_Category_(Unicode)

% max count: 1114112 = 0x110000
% max valid count: 1112064

count :-
    findall(Set, unicode(Set, _Code), Sets),
    list_map(set_count, Sets, Counts),
    list_foldl('$integer_add', Counts, 0, Count),
    portray_clause(user_output, Count).

print(Code) :-
    stream_property(So, alias(user_output)),
    findall(Set-Code, unicode(Set, Code), Sets),
    list_element(Sets, Set-Code),
    set_element(Set, Co),
    char_code(Ch, Co),
    portray_clause(user_output, Co-Code),
    list_map('$stream_put'(char, So), [Ch,'\n']),
    '$stream_flush'(So),
    false.

code(Co, Code) :-
    unicode(Set, Code),
    set_element(Set, Co), !.

code :-
    stream_property(Si, alias(user_input)),
    '$stream_get'(char, Si, Ch),
    char_code(Ch, Co),
    code(Co, Code),
    portray_clause(user_output, Code),
    code.
% echo -n 'ℤ' | ordines -t halt -l verify -g code
