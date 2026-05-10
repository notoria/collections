:- use_module(library(dcgs)).
:- use_module(library(lists)).
:- use_module(library(format)).
:- use_module(library(iso_ext)).
:- use_module(bf_scryer).
:- use_module('../permutation/permutation.pl').

run :-
    length(Ins0, 5),
    arrangementr("+-><[].", Ins0),
    phrase(bf:parse_instr(Ins), Ins0),
    bf:create_vm(Ins, S0),
    format("~q\n", [S0]),
    catch(
        call_with_inference_limit(bf:interpreter(Ins, S0, S), 1048576, R),
        _,
        false
    ),
    (   R == inference_limit_exceeded ->
        format("limit\n", []),
        false
    ;   true
    ),
    format("~q\n", [S]).
