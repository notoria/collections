:- library("format").
:- include("blc").
:- op(950, fx, *). *(_). goal_expansion(*_, true).

print(v(N)) -->
    { N @> 9 }, !, { throw(error(representation_error(variable,N),print//1)) }.
% print(v(N)) -->
%     [A], { '$integer_add'(0'0, N, C), '$char_code'(A, C) }.
print(v(N)) -->
    % { succ(N, N0) },
    term_to_chars(N, []).
print(l(E)) -->
    "\\", print(E).
print(a(E0,E1)) -->
    paren0(E0), paren1(E1).

paren0(v(N)) --> print(v(N)).
paren0(l(E)) --> "(", print(l(E)), ")".
paren0(a(E0,E1)) --> print(a(E0,E1)).

paren1(v(N)) --> print(v(N)).
paren1(l(E)) --> "(", print(l(E)), ")".
paren1(a(E0,E1)) --> "(", print(a(E0,E1)), ")".

test_print :-
    stream_property(So, alias(user_output)),
    % list_length(Cs0, _), phrase(blc_expr(E0), Cs0),
    blc_gen(_, E0),
    blc_type(E0, _),
    \+ blc_reduce(E0, _),
    % portray_clause(user_output, E0),
    phrase(print(E0), Cs),
    list_map('$stream_put'(char, So), Cs),
    '$stream_put'(char, So, '\n'),
    '$stream_flush'(So),
    false.

test_beta :-
    blc_gen(S, E0),
    blc_type(E0, _), \+ blc_reduce(E0, _),
    A0 = a(v(0),l(v(0))),
    % blc_gen(S, A0), blc_type(A0, _), \+ blc_reduce(A0, _),
    M0 = a(E0,A0),
    once((foldl(blc_reduce, M0, M), \+ blc_reduce(M, _))),
    phrase(print(M0), Cs0),
    phrase(print(M), Cs),
    stream_property(So, alias(user_output)),
    list_map(list_map('$stream_put'(char, So)), [Cs0,"=",Cs,"\n"]),
    '$stream_flush'(So),
    false.

test_type :-
    stream_property(So, alias(user_output)),
    blc_nat(S),
    call_nth(blc_gen(S, E0), Nth),
    blc_type(E0, T0),
    blc_nor(E0, E1),
    blc_type(E1, T1),
    \+ variant(T0, T1),
    % \+ T0 = T1,
    subsumes(T1, T0),
    portray_clause(user_error, S-Nth),
    portray_clause(So, [T0,T1]),
    phrase_to_stream((print(E0), " = ", print(E1), "\n"), So),
    '$stream_flush'(So),
    false.

loop(G_2, S0, S) :-
    call(G_2, S0, S1), !,
    loop(G_2, S1,  S).
loop(_G_2, S, S).

cbn0(E0, E) :-
    blc_cbn0(E0, E),
    dif(E0, E).

'@test_whnf0'(Ps, T) :-
    list_element(Ps, T).
'@test_whnf0'(Ps, T) :-
    list_map(@>(T), Ps).
test_whnf0 :-
    Ps0 = [5-572],
    Ps1 = [6-4675,6-4678,6-4695,6-4723],
    Ps2 = [
        7-42703,
        7-43452,
        7-43453,
        7-43454,
        7-43455,
        7-43457,
        7-43458,
        7-43459,
        7-43460,
        7-43461,
        7-43466,
        7-43471,
        7-43472,
        7-43473,
        7-43474,
        7-43475,
        7-43476,
        7-43477,
        7-43479,
        7-43480,
        7-43481,
        7-43482,
        7-43483,
        7-43486,
        7-43515,
        7-43548,
        7-43549,
        7-43550,
        7-43551,
        7-43589,
        7-43592,
        7-43599,
        7-43609,
        7-43620,
        7-43621,
        7-43637,
        7-43705,
        7-43758,
        7-43759,
        7-43760,
        7-43761,
        7-43811,
        7-43814,
        7-43820,
        7-43821,
        7-43831,
        7-43843,
        7-43859,
        7-43873,
        7-43874,
        7-43896,
        7-43938,
        7-43970
    ],
    Ps3 = [
        8-443706,
        8-443709,
        8-443726,
        8-443754,
        8-450130,
        8-450131,
        8-450132,
        8-450133,
        8-450134,
        8-450135,
        8-450136,
        8-450137,
        8-450144,
        8-450145,
        8-450146,
        8-450147,
        8-450148,
        8-450149,
        8-450150,
        8-450151,
        8-450155,
        8-450156,
        8-450157,
        8-450158,
        8-450160,
        8-450161,
        8-450162,
        8-450163,
        8-450164,
        8-450167,
        8-450168,
        8-450169,
        8-450170,
        8-450174,
        8-450175,
        8-450176,
        8-450177,
        8-450178,
        8-450179,
        8-450180,
        8-450181,
        8-450182,
        8-450183,
        8-450184,
        8-450185,
        8-450186,
        8-450205,
        8-450211,
        8-450241,
        8-450242,
        8-450243,
        8-450244,
        8-450245,
        8-450246,
        8-450253,
        8-450254,
        8-450255,
        8-450256,
        8-450257,
        8-450258,
        8-450259,
        8-450260,
        8-450267,
        8-450268,
        8-450269,
        8-450270,
        8-450271,
        8-450272,
        8-450273,
        8-450274,
        8-450275,
        8-450276,
        8-450277,
        8-450278,
        8-450279,
        8-450280,
        8-450281,
        8-450282,
        8-450283,
        8-450284,
        8-450285,
        8-450286,
        8-450287,
        8-450292,
        8-450293,
        8-450296,
        8-450297,
        8-450298,
        8-450299,
        8-450300,
        8-450301,
        8-450302,
        8-450303,
        8-450305,
        8-450309,
        8-450314,
        8-450315,
        8-450318,
        8-450319,
        8-450320,
        8-450321,
        8-450325,
        8-450326,
        8-450327,
        8-450328,
        8-450329,
        8-450330,
        8-450331,
        8-450332,
        8-450333,
        8-450334,
        8-450335,
        8-450336,
        8-450337,
        8-450338,
        8-450339,
        8-450340,
        8-450350,
        8-450353,
        8-450364,
        8-450370
    ],
    Ps4 = [
        8-450517,
        8-450520,
        8-450521,
        8-450523,
        8-450529,
        8-450758,
        8-450759,
        8-450760,
        8-450761,
        8-450770,
        8-450771,
        8-450772,
        8-450773,
        8-450838,
        8-450839,
        8-450840,
        8-450841,
        8-450842,
        8-450843,
        8-450844,
        8-450845,
        8-450983,
        8-450984,
        8-450985,
        8-450986,
        8-450987,
        8-450988,
        8-450989,
        8-450990,
        8-451119,
        8-451120,
        8-451121,
        8-451122,
        8-451124,
        8-451125,
        8-451126,
        8-451127,
        8-451128,
        8-451133,
        8-451138,
        8-451139,
        8-451140,
        8-451141,
        8-451142,
        8-451143,
        8-451144,
        8-451146,
        8-451147,
        8-451148,
        8-451149,
        8-451150,
        8-451153,
        8-451176,
        8-451182,
        8-451215,
        8-451216,
        8-451217,
        8-451218,
        8-451256,
        8-451259,
        8-451266,
        8-451276,
        8-451287,
        8-451288,
        8-451304,
        8-451332,
        8-451333,
        8-451338,
        8-451339,
        8-451352,
        8-451353,
        8-451372,
        8-451373,
        8-451425,
        8-451426,
        8-451427,
        8-451428,
        8-451478,
        8-451481,
        8-451487,
        8-451488,
        8-451498,
        8-451509,
        8-451510,
        8-451526,
        8-451540,
        8-451541,
        8-451563,
        8-451938,
        8-451944,
        8-451978
    ],
    Ps5 = [
        8-452034,
        8-452375,
        8-452376,
        8-452377,
        8-452378,
        8-452387,
        8-452388,
        8-452389,
        8-452390,
        8-452417,
        8-452418,
        8-452431,
        8-452455,
        8-452456,
        8-452457,
        8-452458,
        8-452561,
        8-452562,
        8-452563,
        8-452564,
        8-452565,
        8-452566,
        8-452567,
        8-452568,
        8-452748,
        8-452749,
        8-452750,
        8-452751,
        8-452752,
        8-452753,
        8-452754,
        8-452755,
        8-452897,
        8-452898,
        8-452899,
        8-452900,
        8-452901,
        8-452902,
        8-452903,
        8-452904,
        8-452908,
        8-452909,
        8-452910,
        8-452911,
        8-452913,
        8-452914,
        8-452915,
        8-452916,
        8-452917,
        8-452922,
        8-452927,
        8-452928,
        8-452929,
        8-452930,
        8-452931,
        8-452932,
        8-452933,
        8-452935,
        8-452936,
        8-452937,
        8-452938,
        8-452939,
        8-452942,
        8-452964,
        8-452965,
        8-452970,
        8-452971,
        8-452980,
        8-452981,
        8-452982
    ],
    Ps6 = [
        8-453004,
        8-453005,
        8-453006,
        8-453007,
        8-453039,
        8-453045,
        8-453048,
        8-453054,
        8-453055,
        8-453065,
        8-453076,
        8-453077,
        8-453093,
        8-453122,
        8-453128,
        8-453161,
        8-453162,
        8-453214,
        8-453215,
        8-453216,
        8-453217,
        8-453267,
        8-453270,
        8-453276,
        8-453277,
        8-453287,
        8-453299,
        8-453315,
        8-453329,
        8-453330,
        8-453352,
        8-453383,
        8-453384,
        8-453389,
        8-453390,
        8-453423,
        8-453424,
        8-453447,
        8-453448,
        8-453479,
        8-453480,
        8-453547,
        8-453548,
        8-453549,
        8-453550,
        8-453612,
        8-453615,
        8-453621,
        8-453622,
        8-453632,
        8-453643,
        8-453644,
        8-453660,
        8-453674,
        8-453675,
        8-453697,
        8-453714,
        8-453715,
        8-453743,
        8-453940,
        8-453943,
        8-453960,
        8-453988,
        8-454120,
        8-454135,
        8-454191,
        8-454192,
        8-454193,
        8-454196,
        8-454199,
        8-454225,
        8-454262
    ],
    list_append([Ps0,Ps1,Ps2,Ps3,Ps4,Ps5,Ps6], Ps),
    '$stream_read'(stream(0), _, _, _, S0-Nth0),
    blc_nat(S),
    % S @>= 8,
    S @>= S0,
    call_nth(blc_gen(S, E0), Nth),
    \+ blc_type(E0, _),
    S-Nth @> S0-Nth0,
    % (list_element(Ps, S-Nth) ; list_map(@>(S-Nth), Ps)),
    '@test_whnf0'(Ps, S-Nth),
    portray_clause(stream(1), S-Nth),
    \+ blc_cbn(E0, E1),
    false.

test_whnf :-
    stream_property(So, alias(user_output)),
    % S-Nth = 5-572,
    % S-Nth = 6-4675,
    % S-Nth = 6-4678,
    % S-Nth = 6-4695,
    % S-Nth = 6-3668, % NOR
    blc_nat(S),
    call_nth(blc_gen(S, E0), Nth),
    portray_clause(user_output, S-Nth),
    % call_nth(foldl(cbn0, E0, _), 128),
    \+ blc_cbn(E0, E1),
    % blc_type(E0, T),
    portray_clause(user_error, S-Nth),
    false,
    \+ blc_cbn0(E0, E1),
    % \+ blc_nor(E0, _),
    phrase_to_stream((print(E0), "\n"), So), '$stream_flush'(So),
    % phrase_to_stream((print(E0), " = ", print(E1), "\n"), So), '$stream_flush'(So),
    false.

test_reduce :-
    % blc_nat(S),
    between(0, 9, S),
    call_nth(blc_gen(S, E0), Nth),
    blc_type(E0, _),
    \+ blc_reduce(E0, _),
    Es0 = [E0],
    findall(Es, foldl(blc_reducer, Es0, Es), Ess), list_append(Ess, Es1),
    % list_sorted(@<, Es1, Es),
    portray_clause(user_output, Ess),
    false.

test_closed :-
    stream_property(So, alias(user_output)),
    between(0, 8, S),
    blc_gen(S, E),
    blc_type(E, _),
    phrase_to_stream((blc_expr(E), "\n"), So), '$stream_flush'(So),
    false.

test_read :-
    stream_property(Si, alias(user_input)),
    stream_property(So, alias(user_output)),
    phrase_from_stream((blc_expr(E), "\n"), Si),
    phrase_to_stream((print(E), "\n"), So), '$stream_flush'(So),
    false.

test_mul :-
    stream_property(So, alias(user_output)),
    % \\10
    One = "00000111010",
    % \\\2(10)
    Mul = "0000000111100111010",
    list_append(["01",Mul,One], Code),
    phrase(blc_expr(E0), Code),
    blc_nor(E0, E1),
    blc_eta(E1, E2),
    blc_eta(E2, E3),
    catch(phrase(print(E0), Cs0), _, false),
    catch(phrase(print(E3), Cs1), _, false),
    list_map('$stream_put'(char, So), Cs0),
    '$stream_put'(char, So, '-'),
    list_map('$stream_put'(char, So), Cs1),
    '$stream_put'(char, So, '\n'),
    '$stream_flush'(So),
    false.

test_blc :-
    % \0
    I = "0010",
    % \\1
    K = "0000110",
    % \\\20(10)
    % \x\y\z x z (y z)
    % S = "00 00 00 01 01 1110 10 01 110 10",
    S = "00000001011110100111010",
    % (\\1(\1(20)))(\00)
    % Y = "01  00 00 01 110 00 01 110 01 1110 10 00 01 10 10",
    Y = "0100000111000011100111101000011010",
    % \(\00)(\1(00))
    % Y = "00 01 00 01 10 10 00 01 110 01 10 10",
    % Y = "0001000110100001110011010",
    % \(\1(00))(\1(00))
    % Y = "00 01  00 01 110 01 10 10  00 01 110 01 10 10",
    % Y = "000100011100110100001110011010",
    True = K, % One.
    % \\0
    % list_append(["01",K,I], False), % False = "000010",
    % Cs0 = False,
    False = "000010", % Zero.
    % \0(\\0)(\\1)
    % Not
    Not = "",
    % \\(10(\\0))
    % And
    And = "0000010111010000010",
    % And = "000001010101110100000100000110000010",
    % list_append(["01","01",S,K,K], I), % I = "0010",
    % \\(1(\\1)0)
    % Or
    Or = "00000101110000011010",
    % \\0
    Zero = False,
    % \\10
    One = "00000111010",
    % \\1(10)
    Two = "0000011100111010",
    % \\\1(210)
    Succ = "000000011100101111011010",
    % \\\\31(210)
    % \0(\\\1(210))
    % list_append(["00","00","01","01","110",Succ,"10"], Add),
    % Add = "00 01 10 00 00 00 01 110 01 01 1110 110 10",
    Add = "000110000000011100101111011010",
    % \\\\3(21)0
    % Mul = "0000000001011111001111011010",
    % \\\2(10)
    % Mul = "00 00 00 00 01 01 11110 01 1110 110 10",
    Mul = "0000000111100111010",
    % \\01
    Exp = "00000110110",
    % \\01
    % \\\2(\\0(13))(\1)(\0)
    % Pred = "00 00 00 01 01 01  1110  00 00 01 10 01 110 11110  00 110  00 10",
    Pred = "0000000101011110000001100111011110001100010",
    % IsZero
    % \0(\\0)(\0(\\0)(\\1))(\\0)
    Z = "",
    % \0(\(\\0))(\\1)
    % IsZero = "00 01 01 10 00 00 00 10 00 00 110",
    IsZero = "00010110000000100000110",
    % list_append(["01",Two,Two],Cs0), % Exp
    % list_append(["01",Succ,Zero], Cs0),
    % list_append(["01",Succ,"01",Succ,Zero], Cs0),
    % list_append(["01",Succ,"01",Succ,"01",Succ,Zero], Cs0),
    % list_append(["01","01",Add,Two,Two], Cs0),
    % list_append(["01","01",Mul,Two,Two], Cs0),
    % list_append(["01","01",Exp,Two,Two], Cs0),
    % \\1(1((\\1(10))10))
    % (\\1(10))10
    % "000001110011100101000001110011101011010"
    % Cs0 = "0101000001110011101011010",
    % \\1(1(1(10)))
    Four = "00000111001110011100111010",
    Five = "0000011100111001110011100111010",
    % list_append(["01",Y,Y], Cs0), % loops
    % Factorial
    /*
    \(
        (\\0)
        (
            \1
            (\\0((\\\1(210))(1(\\1)))(1(\\0)))
            (\\0(1(\\1))((\\\2(10))(1(\\1))(1(\\0))))
            % (
            %     \\0
            %     ((\\\1(210))(1(\\1)))
            %     ((\\\2(10))(1(\\0))((\\\1(210))(1(\\1))))
            % )
            (
                \0(\\0)(\\10)
            )
        )
    )
    */
    % Factorial
    list_append([
        "00", "00", "01",
            "01",
                "01",
                    IsZero,
                    "10",
                One,
            "01",
                "01",
                    Mul,
                    "10",
                "01",
                    "110",
                    "01",
                        Pred,
                        "10"], _F),
    % list_element([IsZero,One,Mul,Pred,_F], Cs0),
    % list_append(["01","01",Y,_F,Two], Cs0),
    % list_append(["01","01",Y,_F,Four], Cs0),
    list_append(["01","01",Y,_F,Five], Cs0),
    % TwentyFour = "000001110011100111001110011100111001110011100111001110011100111001110011100111001110011100111001110011100111001110011100111010",
    % list_append(["01","01",Y,_F,TwentyFour], Cs0),
    % list_append(["01","01",Y,True,Four], Cs0), % loops
    % list_append(["01","01","01",IsZero,Zero,Four,Two], Cs0),
    % list_append(["01","01",True,Two,Four], Cs0),
    % _Four = "0000011100100010101010001000001010100010110000000100000110100000011101001010000000001011111001111011010100111001000000010101111000000110011101111000110001010011010000100000101010001011000000010000011010000001110100101000000000101111100111101101010011100100000001010111100000011001110111100011000101001101001000000010101111000000110011101111000110001000000111001110101110110010101000100000101010001011000000010000011010000001110100101000000000101111100111101101010011100100000001010111100000011001110111100011000101001101000010000010101000101100000001000001101000000111010010100000000010111110011110110101001110010000000101011110000001100111011110001100010100110100100000001010111100000011001110111100011000100100000001010111100000011001110111100011000100000011100111010110",
    % Compute.
    phrase(blc_expr(E0), Cs0), % writeq(Cs0), nl, flush_stream(user_output),
    % % blc_reducer(117, E0, Es), % writeq(E0-Es), nl,
    % between(1, 10, Nth),
    % call_nth(list_element(Es, Size-E), Nth),
    % catch(phrase(print(E), Ds), _, false), write(Size), write(' '), list_map(write, Ds), nl, false,
    % between(0, 9, Depth),
    % write(Depth), nl, flush_stream(user_output),
    % once(blc_reduce(Depth, _, E0, E)),
    % phrase(blc_expr(E), Cs), % writeq(Cs), nl, flush_stream(user_output),
    call_by(name, E0, E),
    catch(phrase(print(E0), Ds0), _, false),
    catch(phrase(print(E), Ds), _, false),
    list_map(write, Ds0), write(' '), list_map(write, Ds), nl, flush_stream(user_output),
    false,
    % Test.
    call_nth(expression(E0), ID),
    % list_equisized(Cs0, _),
    % phrase(blc_expr(E0), Cs0),
    % writeq(Cs0), nl,
    ID @> 288743,
    writeq(ID), nl, '$flush_stream'(user_output),
    once(blc_reduce(8, _, E0, E)),
    phrase(blc_expr(E), Cs1),writeq(Cs1), nl,
    catch(phrase(print(E0), Cs0), _, false),
    catch(phrase(print(E), Cs), _, false),
    list_map(write, Cs0), write(' '), list_map(write, Cs), nl,
    false.


expression(E) :-
    list_equisized(Cs, _),
    phrase(blc_expr(E), Cs).

:- include("krivine").
:- library("pio").

choice0(E0, E) :-
    findall(E, blc_reduce(E0, E), Es),
    list_element(Es, E).

'@choice1'(E0) --> findall(E, blc_reduce(E0, E)).

choice1(Es0, Es) :-
    phrase(blc_lazy('@choice1', Es0), Es).

decode(T, l(a(a(v(0),T),E)), E).

encode('0', l(a(a(v(0),l(l(v(1)))),E)), E).
encode('1', l(a(a(v(0),l(l(v(0)))),E)), E).

decode(l(l(v(1))), '0').
decode(l(l(v(0))), '1').

make :-
    stream_property(So, alias(user_output)),
    Nil = l(l(v(0))),
    Cs0 = "1011",
    list_foldl(encode, Cs0, E0, Nil),
    phrase_to_stream((blc_expr(l(E0)), "\n"), So), '$stream_flush'(So),
    false.

:- library("reif").


reduce(E0, E) :-
    nor(E0, E),
    dif(E0, E).

'@reduce'(E0, E) :-
    Se = stream(2), phrase_to_stream((print(E0), "\n"), Se), '$stream_flush'(Se),
    % blc_cbn(E0, E),
    % \+ krivine(E0, E).
    % blc_nor(E0, E).
    krivine0(E0, E).
'@reduce'(v(N), v(N)).
'@reduce'(l(E0), l(E)) :-
    '@reduce'(E0, E).
'@reduce'(a(E0,A), a(E,A)) :-
    '@reduce'(E0, E).
% '@reduce'(a(E,A0), a(E,A)) :-
%     '@reduce'(A0, A).

'@reduce2'(v(N), v(N)) :-
    portray_clause(user_error, v).
'@reduce2'(l(E), l(E)) :-
    portray_clause(user_error, l).
'@reduce2'(a(E0,A), a(E,A)) :-
    % portray_clause(user_error, a),
    blc_nor(E0, E).
    % krivine0(E0, E1),

'@reduce1'(v(N), v(N)).
'@reduce1'(l(E0), l(E)) :-
    blc_cbn(E0, E1),
    % krivine0(E0, E1),
    % E1 = E0,
    % Se = stream(2), phrase_to_stream(("l ", print(E1), "\n"), Se), '$stream_flush'(Se),
    '@reduce2'(E1, E).
'@reduce1'(a(_,_), _) :-
    throw(unimplemented).
    % krivine(E0, E1),
    % '@reduce0'(a(E1,A0), E).

'@reduce0'(E0, E) :-
    % Se = stream(2), phrase_to_stream(("k ", print(E0), "\n"), Se), '$stream_flush'(Se),
    % blc_cbn(E0, E1),
    list_element([krivine0(E0, E1),blc_cbn(E0, E1)], G_0), call(G_0), !,
    % portray_clause(stream(2), k(end)),
    '@reduce1'(E1, E).

level(E0, E) :-
    krivine0(E0, E),
    dif(E0, E), !.
level(v(N), v(N)).
level(l(E0), l(E)) :-
    level(E0, E).
level(a(E0,A0), a(E,A)) :-
    level(E0, E),
    level(A0, A).

'@nor0'(A, v(N), a(v(N),A)).
'@nor0'(A, l(E0), E) :-
    blc_substitute(A, 0, E0, E).
    % blc_nor(E1, E).
'@nor0'(A, a(E1,A1), a(E,A)) :-
    nor(a(E1,A1), E).

'@nor'(A0, v(N), a(v(N),A)) :-
    nor(A0, A).
'@nor'(A0, l(E0), E) :-
    blc_substitute(A0, 0, E0, E).
    % blc_nor(E1, E).
'@nor'(A0, a(E1,A1), a(E,A)) :-
    nor(a(E1,A1), E),
    nor(A0, A).

% normal-order (Normal Form)
nor(v(N), v(N)).
nor(l(E0), l(E1)) :-
    nor(E0, E1).
nor(a(E0,A0), E) :-
    blc_cbn(E0, E1),
    % krivine0(E0, E1),
    % '@nor'(A0, E1, E).
    '@nor0'(A0, E1, E).

machine(So, E0) :-
    krivine0(a(E0,l(l(v(1)))), E1),
    blc_nor(E1, E2),
    % Se = stream(2), phrase_to_stream((print(E1), " ", print(E2), "\n"), Se), '$stream_flush'(Se),
    krivine(a(E0,l(l(v(0)))), E3),
    once(decode(E2, B)),
    '$stream_put'(char, So, B), '$stream_flush'(So),
    machine(So, E3).
% machine(So, E0) :-
%     True = l(l(v(1))),
%     False = l(l(v(0))),
%     portray_clause(user_error, k0),
%     krivine0(a(E0,True), _E1),
%     portray_clause(user_error, k1),
%     blc_nor(_E1, E1),
%     portray_clause(user_error, k2),
%     krivine0(a(E0,False), E2),
%     portray_clause(user_error, k3),
%     % krivine(E0, E1),
%     % krivine(E0, _E1), blc_nor(_E1, E1),
%     % blc_cbn(E0, E1),
%     % krivine(E0, _E1), blc_nor(_E1, E1),
%     % call_nth(foldl(reduce, E0, E1), Nth),
%     % portray_clause(user_error, begin(E0)),
%     % '@reduce0'(E0, E1), Nth = t,
%     % blc_nor(E0, E1),
%     % foldl(nor, E0, E1),
%     % decode(T0, E1, E2),
%     % % portray_clause(user_error, T0),
%     % krivine(T0, T1), once(list_element([l(l(v(1)))-'0',l(l(v(0)))-'1'], T1-B)),
%     % portray_clause(user_error, krivine),
%     % Se = stream(2), phrase_to_stream((term_to_chars(Nth, []), " ", print(E0), " ", print(E1), "\n"), Se), '$stream_flush'(Se),
%     % Bs = [_|_], list_foldl(encode, Bs, E1, E2), list_map('$stream_put'(char, So), Bs), '$stream_flush'(So),
%     % encode(B, E1, _E2),
%     % Se = stream(2), phrase_to_stream(("\n", print(E2), "\n"), Se), '$stream_flush'(Se),
%     % decode(T, E1, E2),
%     decode(E1, B),
%     '$stream_put'(char, So, B), '$stream_flush'(So), !,
%     machine(So, E2).

blc_interpret :-
    stream_property(Si, alias(user_input)),
    stream_property(So, alias(user_output)),
    Nil = l(l(v(0))),
    phrase_from_stream(blc_lazy(blc_identity, Cs0), Si),
    % portray_clause(user_error, Cs0),
    phrase(blc_expr(E0), Cs0, Cs1),
    list_foldl(encode, Cs1, A0, Nil),
    % portray_clause(user_error, E0-Cs1),
    phrase_to_stream(("Term: ", print(E0), "\n"), So), '$stream_flush'(So),
    % phrase_to_stream(("Input: """, Cs1, """\n"), So), '$stream_flush'(So),
    phrase_to_stream(("Input: ", print(A0), "\n"), So), '$stream_flush'(So),
    krivine(a(E0,A0), E),
    machine(So, E),
    !,
    false,
    % false,
    % foldl(blc_reduce, a(E0,Nil), E1),
    call_nth(foldl(blc_reducer, [a(E0,A0)], Es), Nth), list_element(Es, E1),
    % blc_nor(a(E0,A0), E1),
    % krivine(a(E0,A0), E1),
    % encode(B, E1, E2),
    phrase_to_stream((term_to_chars(Nth, []), ". ", print(E1), "\n"), So),
    '$stream_flush'(So),
    % phrase_to_stream(([B], " ", print(E1), " ", print(E2), "\n"), So), '$stream_flush'(So),
    % phrase(blc_expr(E1), Cs1),
    % phrase_to_stream(blc_lazy(blc_identity, Cs1), So), '$stream_flush'(So),
    false.

% foldl(_G__3, [], S, S) --> [].
% foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

/*
S = \\\20(10)
K = \\1
SKK = (\\\20(10))(\\1)(\\1)
    = (\\(\\1)0(10))(\\1)
    = (\\(\1)(10))(\\1)
    = (\\0)(\\1)
    = \0
% */

% cat self.blc | tr -cd "01"
