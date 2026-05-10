:- use_module(library(debug)).
:- use_module(library(dcgs)).
:- use_module(lexer).

% AST.

program --> declarations.

% Declarations.
declarations --> [].
declarations --> declaration, declarations.

declaration --> class.
declaration --> fun.
declaration --> var.
declaration --> statement.

class --> [class, id(_)], ([<, id(_)], ! '|' []), "{", functions, "}".

fun --> [fun], function.
var --> [var, id(_)], ([=], expression, ! '|' []), [;].

% Statements.
statement --> expr.
statement --> for.
statement --> if.
statement --> print.
statement --> return.
statement --> while.
statement --> block.

expr --> expression, [;].

for -->
    [for], "(",
    (var '|' expr '|' [;]), !,
    (expression '|' []), !, [;],
    (expression '|' []), !,
    ")", statement.

if --> [if], "(", expression, ")", statement, else.

else --> [else], !, statement.
else --> [].

print --> [print], expression, [;].

return --> [return], (expression '|' []), !, [;].

while --> [while], "(", expression, ")", statement.

block --> "{", declarations, "}".

% Expressions.
expression --> assignment.

% assignment --> call_, [=], !, assignment. % Hack for "super.a = a;".
assignment --> (call_, "." '|' []), [id(_), =], !, assignment.
assignment --> or.

or --> and, or_s.
or_s --> [or], !, and, or_s.
or_s --> [].

and --> equality, and_s.
and_s --> [and], !, equality, and_s.
and_s --> [].

equality --> comparison, equalities.
equalities --> [O], { member(O, [\=, ==]) }, !, comparison, equalities.
equalities --> [].

comparison --> term, comparisons.
comparisons --> [O], { member(O, [>, >=, <, =<]) }, !, term, comparisons.
comparisons --> [].

term --> factor, terms.
terms --> [O], { member(O, [-, +]) }, !, factor, terms.
terms --> [].

factor --> unary, factors.
factors --> [O], { member(O, [/, *]) }, !, unary.
factors --> [].

unary --> [O], { member(O, [\+, -]) }, !, unary.
unary --> call_.

call_ --> primary, calls.
calls --> "(", arguments, ")", calls.
calls --> ".", [id(_)], calls.
calls --> [].

primary -->
    [T], { member(T, [number(_), string(_), id(_), true, false, nil, this]) }.
primary --> "(", expression, ")".
primary --> [super, '.', id(_)].

% Utility rules.
functions --> function, !, functions.
functions --> [].

function --> [id(_)], "(", parameters, ")", block.

parameters --> [id(_)], !, parameters_.
parameters --> [].
parameters_ --> ",", !, [id(_)], parameters_.
parameters_ --> [].

arguments --> expression, !, arguments_.
arguments --> [].
arguments_ --> ",", !, expression, arguments_.
arguments_ --> [].




:- use_module(library(lists), [append/2]).
:- use_module(library(pio)).

test :-
    path(P),
    test(P),
    false.

test(Path0) :-
    atom_chars(Path0, Path1),
    append(["../",Path1,".lox"], Path2),
    atom_chars(Path, Path2),
    writeq(Path), nl, flush_output(user_output),
    phrase_from_file(seq(Cs), Path), !,
    test_lexer(Cs, Ts),
    test_parser(Ts).

test_lexer(Cs, Ts) :-
    phrase(tokens(Ts), Cs), !.
test_lexer(_, _) :-
    writeq('Lexer failed'), nl,
    false.

test_parser(Ts) :-
    phrase(program, Ts), !.
test_parser(_) :-
    writeq('Parser failed'), nl,
    false.


path('3').
path('40').
path('394').
path(add).
path(add_bool_nil).
path(add_bool_num).
path(add_bool_string).
path(add_nil_nil).
path(add_num_nil).
path(add_string_nil).
path(after_else).
path(after_if).
path(after_while).
path(and).
path(and_truth).
path(arguments).
path(arity).
path(assign_to_closure).
path(assign_to_shadowed_later).
path(associativity).
path(at_top_level).
path(binary_trees).
path(body_must_be_block).
path(bool).
path(bound_method).
path(call_function_field).
path(call_init_early_return).
path(call_init_explicitly).
path(call_nonfunction_field).
path(call_other_method).
path(call_same_method).
path(class_in_body).
path(class_in_else).
path(class_in_then).
path(closed_closure_in_function).
path(close_over_function_parameter).
path(close_over_later_variable).
path(close_over_method_parameter).
path(closure).
path(closure_in_body).
path(collide_with_parameter).
path(comparison).
path(constructor).
path(dangling_else).
path(decimal_point_at_eof).
path(default).
path(default_arguments).
path(divide).
path(divide_nonnum_num).
path(divide_num_nonnum).
path(duplicate_local).
path(duplicate_parameter).
path(early_bound).
path(early_return).
path(else).
path(empty).
path(empty_block).
path(empty_body).
path(empty_file).
path(equality).
path(equals).
path(equals_class).
path(equals_method).
path(error_after_multiline).
path(evaluate).
path(extra_arguments).
path(fib).
path(fun_in_body).
path(fun_in_else).
path(fun_in_then).
path(get_and_set_method).
path(get_on_bool).
path(get_on_class).
path(get_on_function).
path(get_on_nil).
path(get_on_num).
path(get_on_string).
path(global).
path(greater_nonnum_num).
path(greater_num_nonnum).
path(greater_or_equal_nonnum_num).
path(greater_or_equal_num_nonnum).
path(grouping).
path(identifiers).
path(if).
path(indirectly_inherited).
path(infix_operator).
path(inherited_method).
path(inherit_from_function).
path(inherit_from_nil).
path(inherit_from_number).
path(inherit_methods).
path(inherit_self).
path(init_not_method).
path(instantiation).
path(invocation).
path(in_function).
path(in_method).
path(in_middle_of_block).
path(in_nested_block).
path(keywords).
path(leading_dot).
path(less_nonnum_num).
path(less_num_nonnum).
path(less_or_equal_nonnum_num).
path(less_or_equal_num_nonnum).
path(line_at_eof).
path(literal).
path(literals).
path(local).
path(local_from_method).
path(local_inherit_other).
path(local_inherit_self).
path(local_mutual_recursion).
path(local_recursion).
path(local_reference_self).
path(loop_too_large).
path(many).
path(method).
path(method_binds_this).
path(method_call).
path(missing_argument).
path(missing_arguments).
path(missing_comma_in_parameters).
path(multiline).
path(multiply).
path(multiply_nonnum_num).
path(multiply_num_nonnum).
path(mutual_recursion).
path(nan_equality).
path(negate).
path(negate_nonnum).
path(nested_call_with_arguments).
path(nested_class).
path(nested_closure).
path(nil).
path(not).
path(not_class).
path(not_equals).
path(not_found).
path(no_reuse_constants).
path(no_superclass_bind).
path(no_superclass_call).
path(no_superclass_method).
path(num).
path(numbers).
path(object).
path(only_line_comment).
path(only_line_comment_and_line).
path(on_instance).
path(open_closure_in_function).
path(or).
path(or_truth).
path(parameters).
path(parenthesized).
path(parenthesized_superclass).
path(parse).
path(precedence).
path(prefix_operator).
path(print).
path(print_bound_method).
path(properties).
path(punctuators).
path(reassign_superclass).
path(recursion).
path(redeclare_global).
path(redefine_global).
path(reference_closure_multiple_times).
path(reference_self).
path(refer_to_name).
path(return_closure).
path(return_inside).
path(return_in_nested_function).
path(return_nil_if_no_value).
path(return_value).
path(reuse_closure_slot).
path(scope).
path(scope_reuse_in_different_blocks).
path(set_evaluation_order).
path(set_fields_from_base_class).
path(set_on_bool).
path(set_on_class).
path(set_on_function).
path(set_on_nil).
path(set_on_num).
path(set_on_string).
path(shadow_and_local).
path(shadow_closure_with_local).
path(shadow_global).
path(shadow_local).
path(stack_overflow).
path(statement_condition).
path(statement_increment).
path(statement_initializer).
path(string).
path(strings).
path(string_equality).
path(subtract).
path(subtract_nonnum_num).
path(subtract_num_nonnum).
path(super_at_top_level).
path(super_in_closure_in_inherited_method).
path(super_in_inherited_method).
path(super_in_top_level_function).
path(super_without_dot).
path(super_without_name).
path(syntax).
path(this_at_top_level).
path(this_in_method).
path(this_in_superclass_method).
path(this_in_top_level_function).
path(too_many_arguments).
path(too_many_constants).
path(too_many_locals).
path(too_many_parameters).
path(too_many_upvalues).
path(to_this).
path(trailing_dot).
path(trees).
path(truth).
path(undefined).
path(undefined_global).
path(undefined_local).
path(unexpected_character).
path(unicode).
path(uninitialized).
path(unreached_undefined).
path(unterminated).
path(unused_closure).
path(unused_later_closure).
path(use_false_as_var).
path(use_global_in_initializer).
path(use_local_in_initializer).
path(use_nil_as_var).
path(use_this_as_var).
path(var_in_body).
path(var_in_else).
path(var_in_then).
path(whitespace).
path(zoo).
path(zoo_batch).
