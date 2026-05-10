:- library("dcg").
:- library("list").


id(E) --> [E].

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

foldl(G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

/*

trait Trait0 {}
trait Trait1 {}
// trait2([trait0], [a0-[trait1]]).
trait Trait2: Trait0 {
    type A0: Trait1;
}

struct Type;
// impl('Trait', 'Type', ['A0'='()']).
impl Trait for Type { type A0 = (); }

*/

trait(t(I)) -->
    " ",
    { '$integer_chars'(I, Cs) },
    "trait Tr",
    map(id, Cs),
    " {}".
trait(t(I,I0)) -->
    " ",
    { '$integer_chars'(I, Cs), '$integer_chars'(I0, Cs0) },
    "trait Tr",
    map(id, Cs),
    ": Tr",
    map(id, Cs0),
    " {}".

impl(i(I)) -->
    " ",
    { '$integer_chars'(I, Cs) },
    "impl<T> Tr", map(id, Cs), " for T {}".
impl(i(I,I0)) -->
    " ",
    { '$integer_chars'(I, Cs), '$integer_chars'(I0, Cs0) },
    "impl<T: Tr", map(id, Cs0), "> Tr", map(id, Cs), " for T {}".

traits(N, Ts) :-
    list_length(Ts, N),
    Ts = [0|_],
    list_chain(succ, Ts).

inherence(Ts0, Ts) :-
    phrase(map('@inherit'(Ts0), Ts0), Ts),
    \+ (list_foldl(tcycle, _, s(T,Ts), s(T,Us)), dif(Ts, Us)).

'@inherit'(Ts0, T) --> [t(T)].
% '@inherit'(Ts0, T) --> { list_element(Ts0, T0), dif(T, T0) }, [t(T,T0)].

tcycle(_, s(T0,Ts0), s(T,Ts)) :-
    list_select(t(T0,T), Ts0, Ts).

implementation(Ts0, Is) :-
    phrase(map('@impl'(Ts0), Ts0), Is).

'@impl'(Ts0, T) --> [i(T)].
'@impl'(Ts0, T) --> { list_element(Ts0, T0), dif(T, T0) }, [i(T,T0)].

impls(Ts0, []).
impls(Ts0, [I|Is]) :-
    impl0(Ts0, I),
    list_chain(impl0(Ts0), [I|Is]).

impl0(Ts0, I0) :-
    list_element(Ts0, T),
    I0 = i(T).
impl0(Ts0, I0) :-
    list_map(list_element(Ts0), [T0,T]),
    % list_foldl(list_select, [T0,T], Ts0, _),
    I0 = i(T,T0).

impl0(Ts0, I0, I) :-
    impl0(Ts0, I),
    I0 @< I.

check(_, N, N0) -->
    { succ(N0, N), '$integer_chars'(N0, Cs) },
    " fn check", map(id, Cs), "<T: Tr", map(id, Cs), ">() {}",
    " check", map(id, Cs), "::<()>();".

program(N, Ts, Is) -->
    map(trait, Ts),
    map(impl, Is),
    % { '$integer_chars'(I, Cs) },
    % " fn check<T: Tr", map(id, Cs), ">() {}",
    % " fn main() { check::<()>() }",
    " fn main() {", foldl(check, _, N, 0), " }",
    "\n".

generate :-
    N = 8,
    traits(N, Ts0),
    inherence(Ts0, Ts),
    % succ(N, L),
    % between(0, L, In),
    % list_length(Is, In),
    % impls(Ts0, Is),
    implementation(Ts0, Is),
    % succ(N0, N),
    phrase(program(N, Ts, Is), Cs),
    '$put_chars'(user_output, Cs),
    '$flush_stream'(user_output),
    false.

% fn check<T: Trait>() {}
% check::<Type<_>>() {}
