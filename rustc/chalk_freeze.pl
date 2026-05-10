:- use_module(library(freeze)).

% I = impl(Ty, Trait, [AssociatedTypes], [Goals])
% I = impl(T, 'PartialEq(U)', [], [])
% I = impl(T, 'Eq', [], [impl(T, 'PartialEq'(T), [], [])])
% I = impl(_, 'Iterator', ['Item'(_)], [])
% _ = impl(I, 'IntoIterator', ['Item'(T), 'IntoIter'(I)], [impl(I, 'Iterator', ['Item'(T)], [])])

% _ = impl('Vec'(T), 'Iterator', ['Item'(T)], [])
% _ = impl('Vec'(T), 'Clone', [], [impl(T, 'Clone', [], [])])
% _ = impl('Vec'(T), 'PartialEq'('Vec'(U)), [], [impl(T, 'PartialEq'(U), [], [])])
% _ = impl('Vec'(T), 'Eq', [], [impl(T, 'Eq', [], [])])
% _ = impl(u32, 'Add'(u32), ['Output'(u32)], [impl(u32, 'Clone', [], [])])
% _ = impl(u32, 'Copy', [], [impl(u32, 'Clone')])
% _ = impl(u32, 'Clone', [], [])

% trait(Trait, Type, AssociatedTypes, Goals).
trait('Magic', Self, [], [impl('Copy', Self, [])]).

trait('Sized', Self, [], []).
trait('Copy', Self, [], [impl('Clone', Self, [])]).
trait('Clone', Self, [], [impl('Sized', Self, [])]).
trait('Borrow'(Borrowed), Self, [], []).
trait('ToOwned', Self, ['Owned'(T)], [impl('Borrow'(Self), T, [])]).

trait('Iterator', Self, ['Item'(_)], []).

trait('PartialEq'(Rhs), Self, [], []).
trait('Eq', Self, [], [impl('PartialEq'(Self), Self, [])]).
trait('PartialOrd'(Rhs), Self, [], [impl('PartialEq'(Rhs), Self, [])]).
trait('Ord', Self, [], [impl('Eq', Self, []), impl('PartialOrd'(Self), Self, [])]).

% impl(Trait, Type, AssociatedTypes).
impl(Trait, Type, AssociatedTypes) :-
    var(Type), !,
    freeze(Type, impl(Trait, Type, AssociatedTypes)),
    trait(Trait, Type, AssociatedTypes, Gs),
    map(call, Gs).

impl('Magic', T, []) :-
    false,
    impl('Magic', T, []),
    trait('Magic', T, [], Gs),
    map(call, Gs).
impl('Copy', T, []) :-
    impl('Magic', T, []),
    trait('Copy', T, [], Gs),
    map(call, Gs).

impl('Sized', isize, []) :-
    trait('Sized', isize, [], Gs),
    map(call, Gs).
impl('Sized', usize, []) :-
    trait('Sized', usize, [], Gs),
    map(call, Gs).
impl('Sized', &(shared,T), []) :-
    trait('Sized', &(shared,T), [], Gs),
    map(call, Gs).
impl('Sized', '$tuple'(Ts), []) :-
    map(impl('Sized'), Ts, _),
    trait('Sized', '$tuple'(Ts), [], Gs),
    map(call, Gs).
impl('Sized', 'Vec'(T), []) :-
    impl('Sized', T, []),
    trait('Sized', 'Vec'(T), [], Gs),
    map(call, Gs).

impl('Copy', isize, []) :-
    trait('Copy', isize, [], Gs),
    map(call, Gs).
impl('Copy', usize, []) :-
    trait('Copy', usize, [], Gs),
    map(call, Gs).
impl('Copy', &(shared,T), []) :-
    trait('Copy', &(shared,T), [], Gs),
    map(call, Gs).
impl('Clone', T, []) :-
    impl('Copy', T, []),
    trait('Clone', T, [], Gs),
    map(call, Gs).

impl('Clone', 'Vec'(T), []) :-
    impl('Clone', T, []),
    trait('Clone', 'Vec'(T), [], Gs),
    map(call, Gs).
impl('Clone', 'Box'(T), []) :-
    impl('Clone', T, []),
    trait('Clone', 'Box'(T), [], Gs),
    map(call, Gs).
impl('Clone', 'Box'('$slice'(T)), []) :-
    impl('Clone', T, []),
    trait('Clone', 'Box'('$slice'(T)), [], Gs),
    map(call, Gs).
impl('Clone', '$tuple'(Ts), []) :-
    map(impl('Clone'), Ts, _),
    trait('Clone', '$tuple'(Ts), [], Gs),
    map(call, Gs).

impl('Borrow'(T), T, []) :-
    trait('Borrow'(T), T, [], Gs),
    map(call, Gs).
% impl('Borrow'(T), &(shared, T), []).
% impl('Borrow'(T), &(unique, T), []).
impl('Borrow'(T), 'Rc'(T), []) :-
    trait('Borrow'(T), 'Rc'(T), [], Gs),
    map(call, Gs).
impl('Borrow'(T), 'Arc'(T), []) :-
    trait('Borrow'(T), 'Arc'(T), [], Gs),
    map(call, Gs).
impl('Borrow'(str), 'String', []) :-
    trait('Borrow'(str), 'String', [], Gs),
    map(call, Gs).

impl('ToOwned', T, ['Owned'(T)]) :-
    impl('Clone', T, []),
    trait('ToOwned', T, ['Owned'(T)], Gs),
    map(call, Gs).
impl('ToOwned', str, ['Owned'('String')]) :-
    trait('ToOwned', str, ['Owned'('String')], Gs),
    map(call, Gs).

impl('Iterator', 'IntoIter'(T), ['Item'(T)]).
impl('Iterator', 'Enumerate'(T), ['Item'('$tuple'([usize,T]))]).

impl('PartialEq'(str), str, []) :-
    trait('PartialEq'(str), str, [], Gs),
    map(call, Gs).
impl('PartialEq'('Vec'(U)), 'Vec'(T), []) :-
    impl('PartialEq'(U), T, []),
    trait('PartialEq'('Vec'(U)), 'Vec'(T), [], Gs),
    map(call, Gs).
impl('Eq', str, []) :-
    trait('Eq', str, [], Gs),
    map(call, Gs).
impl('Eq', 'Vec'(T), []) :-
    impl('Eq', T, []),
    trait('Eq', 'Vec'(T), [], Gs),
    map(call, Gs).
impl('PartialOrd'(str), str, []) :-
    trait('PartialOrd'(str), str, [], Gs),
    map(call, Gs).
impl('PartialOrd'('Vec'(T)), 'Vec'(T), []) :-
    impl('PartialOrd'(T), T, []),
    trait('PartialOrd'('Vec'(T)), 'Vec'(T), [], Gs),
    map(call, Gs).
impl('Ord', str, []) :-
    trait('Ord', str, [], Gs),
    map(call, Gs).
impl('Ord', 'Vec'(T), []) :-
    impl('Ord', T, []),
    trait('Ord', 'Vec'(T), [], Gs),
    map(call, Gs).

'Magic'([], T, []) :-
    'Magic'([], T, []),
    % Trait definition.
    'Copy'([], T, []).

'Copy'([], isize, []).
'Copy'([], usize, []).
% 'Copy'([], &(shared,_), []).
'Copy'([], *(const,_), []).
'Copy'([], *(mut,_), []).
'Copy'([], '$tuple'(Ts), []) :-
    map('Copy'([]), Ts, _).
'Clone'([], T, []) :-
    'Copy'([], T, []).
'Clone'([], 'Vec'(T), []) :-
    'Clone'([], T, []).
'Clone'([], 'Box'(T), []) :-
    'Clone'([], T, []).
'Clone'([], 'Box'('$slice'(T)), []) :-
    'Clone'([], T, []).
'Clone'([], '$tuple'(Ts), []) :-
    map('Clone'([]), Ts, _).
'Clone'([], 'Rc'(_), []).
'Iterator'([], 'IntoIter'(T), ['Item'(T)]).
'Iterator'([], 'Enumerate'(T), ['Item'('$tuple'([usize,T]))]).

'PartialEq'(['Vec'(U)], 'Vec'(T), []) :-
    'PartialEq'([U], T, []).
'Eq'([], 'Vec'(T), []) :-
    'Eq'(T, [], []),
    % Trait definition.
    'PartialEq'(['Vec'(T)], 'Vec'(T), []).
'PartialOrd'(['Vec'(U)], 'Vec'(T), []) :-
    'PartialOrd'([U], T, []),
    % Trait definition.
    'PartialEq'(['Vec'(T)], 'Vec'(T), []).
'Ord'([], 'Vec'(T), []) :-
    'Ord'([], T, []),
    % Trait definition.
    'Eq'([], 'Vec'(T), []),
    'PartialOrd'(['Vec'(T)], 'Vec'(T), []).

prove(Is, Cs) :-
    map(solve(Is), Cs).

solve(Is, I) :-
    copy_term(Is, Is0),
    element(Is0, I),
    arg(4, I, Is1),
    map(solve(Is), Is1).

% Special type: *(mut,_), *(const,_), '$fn'([_|_],_), &(unique,_), &(shared,_), '$slice'(_), '$array'(_,_), '$tuple'([_|_]), ...
db(Is) :-
    Is0 = [
        impl('Enumerator'(T), 'Iterator', ['Item'('$tuple'([usize,I]))], [impl(T, 'Iterator', ['Item'(I)], [])]),
        impl('IntoIter'(T), 'Iterator', ['Item'(T)], []),

        impl(I, 'IntoIterator', ['Item'(T), 'IntoIter'(I)], [impl(I, 'Iterator', ['Item'(T)], [])]),
        impl('Vec'(T), 'Iterator', ['Item'(T)], []),
        impl('Vec'(T), 'Clone', [], [impl(T, 'Clone', [], [])]),
        impl('Vec'(T), 'PartialEq'('Vec'(U)), [], [impl(T, 'PartialEq'(U), [], [])]),
        impl('Vec'(T), 'Eq', [], [impl('Vec'(T), 'PartialEq'(T), [], []),impl(T, 'Eq', [], [])]),

        impl(u32, 'Copy', [], [impl(u32, 'Clone', _, _)]),
        impl(u32, 'Clone', [], []),
        impl(usize, 'Copy', [], [impl(usize, 'Clone', _, _)]),
        impl(usize, 'Clone', [], []),

        impl(T, 'Magic', [], [impl(T, 'Copy', _, _),impl(T, 'Magic', _, _)]),
        impl('Box'(T), 'Clone', [], [impl(T, 'Clone', _, _)]),
        impl('Rc'(_), 'Clone', [], [])
    ],
    map(
        impl_clone,
        [bool,char,f32,f64,'$fn'(_,_),i128,i16,i32,i64,i8,isize,*(mut,_),*(const,_),&(shared,_),str,u128,u16,u32,u64,u8,usize],
        Impls0
    ),
    % Impls = [impl('$tuple'(Types), 'Clone', [], [map(impl('Clone'), Types)])],
    map(
        impl_copy,
        [bool,char,f32,f64,'$fn'(_,_),i128,i16,i32,i64,i8,isize,*(mut,_),*(const,_),&(shared,_),u128,u16,u32,u64,u8,usize],
        Impls1
    ),
    map(copy_term, Is0, Is).

impl_clone(T, impl(T,'Clone',[],[])).
impl_copy(T, impl(T,'Copy',[],[impl(T,'Clone',_,_)])).

test :-
    db(Is),
    % solve(Is, impl('Vec'(T), 'IntoIterator', ['Item'(U), 'IntoIter'(I)], _)), T == U, I == 'Vec'(T),
    % solve(Is, impl('Vec'(T), 'Clone', [], _)), T == u32,
    prove(Is, [impl(T, 'Clone', _, _), impl('IntoIter'(T), 'Iterator', ['Item'(U)], _)]), T == U,
    true.

% type(T, Traits, Lifetimes).
% type(T, Traits). % Accumulation of traits?


