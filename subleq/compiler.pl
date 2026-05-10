% A compiler for subleq with x86_64.

:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).

% subleq(A, B, C)
instructions([]) --> [].
instructions([I|Is]) --> instruction(I), instructions(Is).

% GNU AS
% instruction(label(Cs)) -->
%     format_("~s:", [Cs]).
% instruction(subleq(A, B, Cs)) -->
%     format_("subq ~q, ~q", [B, A]),
%     format_("cmpq $0, ~q", [A]),
%     format_("jle  ~s", [Cs]).

% NASM
instruction(label(Cs)) -->
    format_("~s:", [Cs]).
instruction(subleq(A,B,Cs)) -->
    format_("sub ~q, ~q", [A,B]),
    format_("cmp ~q, 0", [A]),
    format_("jle ~s", [Cs]).

% byte, word, dword, qword
