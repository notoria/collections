% Statement.
statement(assign(Place, Rvalue)) :-
    place(Place),
    rvalue(Rvalue).
statement(noop).
statement(fake_read(Place)) :-
    place(Place).

% Rvalue.
rvalue(use(Operand)) :-
    operand(Operand).
rvalue(repeat(Operand, Constant)) :-
    operand(Operand),
    constant(Constant).
rvalue(ref(Lt, Kind, Place)) :-
    lifetime(Lt),
    ref_kind(Kind),
    place(Place).
rvalue(addr_of(Kind, Place)) :-
    ref_kind(Kind),
    place(Place).
rvalue(len(Place)) :-
    place(Place).
rvalue(apply(Operand0, BinaryOp, Operand1)) :-
    operand(Operand0),
    binary_op(BinaryOp),
    operand(Operand1).
rvalue(checked(Operand0, BinaryOp, Operand1)) :-
    operand(Operand0),
    binary_op(BinaryOp),
    operand(Operand1).
rvalue(aggregate(Kind, Operands)) :-
    aggregate_kind(Kind),
    all(operand, Operands).
rvalue(cast(Operand, Type)) :-
    operand(Operand),
    type(Type).

binary_op(arithmetic(Op)) :-
    element([add,substract,multiply,divide], Op).
binary_op(comparison(Op)) :-
    element([less,less_equal,greater,greater_equal], Op).

aggregate_kind(tuple).
aggregate_kind(adt).

% Terminator.
terminator(goto(BBId)).
terminator(resume).
terminator(abort).
terminator(return).
terminator(unreachable).
terminator(drop(Place, BBIds)) :-
    place(Place).
terminator(call(Operand, Operands, Place, BBIds)) :-
    all(operand, [Operand|Operands]),
    place(Place).

operand(move(Place)) :-
    place(Place).
operand(copy(Place)) :-
    place(Place).
operand(constant(Constant)) :-
    constant(Constant).

constant(number(Number)) :-
    number(Number).
constant(boolean(true)).
constant(boolean(false)).
constant(fn_ptr(Id, Parameters)) :-
    all(parameter, Parameters).
constant(tuple(Constants)) :-
    all(constant, Constants).

% Place.
place(LocalId, Projections) :-
    all(projection, Projections).

% Projection.
projection(deref).
projection(field(Id)).
projection(index(LocalId)).
projection(downcast(VariantId)).
