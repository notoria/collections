:- library("list").


%
%     U
% B L F R
%   D
%

rotate_cube(
    'U',
    cube(Us0,[B|Bs],[L|Ls],[F|Fs],[R|Rs],Ds),
    cube(Us,[L|Bs],[F|Ls],[R|Fs],[B|Rs],Ds)
) :-
    rotate_cw(Us0, Us).
rotate_cube(
    'y',
    cube(Us0,Bs0,Ls0,Fs0,Rs0,Ds0),
    cube(Us,Bs,Ls,Fs,Rs,Ds)
) :-
    Fs0 = Us,
    list_foldl(call, [list_reversed,list_map(list_reversed)], Us0, Bs),
    rotate_ccw(Ls0, Ls),
    list_transpose(Ds0, Fs),
    rotate_cw(Rs0, Rs),
    list_transpose(Bs0, Ds).
rotate_cube('F', cube(Us0,Bs0,Ls0,Fs0,Rs0,Ds0), cube(Us,Bs,Ls,Fs,Rs,Ds)) :-
    rotate_cw(Fs0, Fs),
    rotate_cw(Rs0, [R|Rs1]),
    rotate_ccw(Ls0, [L|Ls1]),
% rotate_cube('R', cube(U0,B0,L0,F0,R0,D), cube(U,B,L,F,R,D)) :-

% rotate_cube('F', cube(F0,R0,U0,B0,L0,D), cube(F,R,U,B,L,D)) :-
%     rotate_cw(F0, F),
%     rotate_front(f(R0,U0,L0,D0), f(R,U,L,D)).

rotate_ccw(Rows0, Rows) :-
    list_foldl(call, [list_transpose,list_reversed], Rows0, Rows).
rotate_cw(Rows0, Rows) :-
    list_foldl(call, [list_reversed,list_transpose], Rows0, Rows).

% rotate_up(f([F|Fs],[R|Rs],[B|Bs],[L|Ls]), f([R|Fs],[B|Rs],[L|Bs],[F|Ls])).
% 
% rotate_front(f(R0,U0,L0,D0), f(R,U,L,D)) :-
%     rotate_cw(R0,R1),
