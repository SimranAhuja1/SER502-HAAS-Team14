% evaluator.pl
% Purpose: Runtime evaluator for the HAAS language.
% Executes the AST produced by the parser.

:- module(evaluator, [
    evaluate/2, 
    evaluate_statements/4,
    empty_env/1,
    update_env/4,
    lookup_env/3,
    set_output_file/1, 
    clear_output_file/0]).

% Dynamic predicate for output file and management predicates ===
:- dynamic output_file/1.

% set_output_file(+FilePath)
% Sets the file to which print output will be written in addition to the console
set_output_file(FilePath) :-
    retractall(output_file(_)),
    assertz(output_file(FilePath)).

% clear_output_file
% Clears any output file setting, reverting to console-only output
clear_output_file :-
    retractall(output_file(_)).

:- discontiguous evaluate_statement/4.

% evaluate(+AST, -Result)
% Evaluates the given AST and returns the final result.
evaluate(program(Statements), Result) :-
    empty_env(Env),
    evaluate_statements(Statements, Env, _, Result).

% evaluate_statements(+Statements, +Env, -NewEnv, -Result)
% Evaluates a list of statements in sequence.
evaluate_statements([], Env, Env, nil).
evaluate_statements([Stmt], Env, NewEnv, Result) :-
    evaluate_statement(Stmt, Env, NewEnv, Result).
evaluate_statements([Stmt|Rest], Env, FinalEnv, Result) :-
    evaluate_statement(Stmt, Env, IntermediateEnv, _),
    evaluate_statements(Rest, IntermediateEnv, FinalEnv, Result).

% evaluate_statement(+Statement, +Env, -NewEnv, -Result)
% Evaluates a single statement.

% Assignment
evaluate_statement(assign(Id, Expr), Env, NewEnv, Value) :-
    evaluate_expression(Expr, Env, Value),
    update_env(Env, Id, Value, NewEnv).

% evaluate_expression_list(+ExprList, +Env, -Values)
% Evaluates a list of expressions and returns their values.
evaluate_expression_list([], _, []).
evaluate_expression_list([Expr|Rest], Env, [Value|Values]) :-
    evaluate_expression(Expr, Env, Value),
    evaluate_expression_list(Rest, Env, Values).
    
% Print statement
evaluate_statement(print(ExprList), Env, Env, nil) :-
    evaluate_expression_list(ExprList, Env, Values),
    print_values(Values).

% Ternary conditional
evaluate_statement(ternary(Cond, TrueExpr, FalseExpr), Env, NewEnv, Value) :-
    evaluate_expression(Cond, Env, CondValue),
    (is_truthy(CondValue) ->
        evaluate_expression(TrueExpr, Env, Value)
    ;
        evaluate_expression(FalseExpr, Env, Value)
    ),
    NewEnv = Env.

% If-Then-Else statement
evaluate_statement(if_then_else(Cond, Then, Else), Env, NewEnv, Result) :-
    evaluate_expression(Cond, Env, CondValue),
    (is_truthy(CondValue) ->
        evaluate_statements(Then, Env, NewEnv, Result)
    ;
        evaluate_statements(Else, Env, NewEnv, Result)
    ).

% If statement (matches parsers AST structure)
evaluate_statement(if(Cond, Then, Else), Env, NewEnv, Result) :-
    evaluate_expression(Cond, Env, CondValue),
    (is_truthy(CondValue) ->
        evaluate_statements(Then, Env, NewEnv, Result)
    ;
        evaluate_statements(Else, Env, NewEnv, Result)
    ).

% If-Then statement
evaluate_statement(if_then(Cond, Then), Env, NewEnv, Result) :-
    evaluate_expression(Cond, Env, CondValue),
    (is_truthy(CondValue) ->
        evaluate_statements(Then, Env, NewEnv, Result)
    ;
        NewEnv = Env, Result = nil
    ).

% While loop
evaluate_statement(while(Cond, Body), Env, NewEnv, nil) :-
    evaluate_while_loop(Cond, Body, Env, NewEnv).

% For loop
evaluate_statement(for(Init, Limit, Body), Env, NewEnv, nil) :-
    evaluate_statement(Init, Env, Env1, _),
    evaluate_for_loop(Init, Limit, Body, Env1, NewEnv).

% Helper for while loop evaluation
evaluate_while_loop(Cond, Body, Env, NewEnv) :-
    evaluate_expression(Cond, Env, CondValue),
    (CondValue == true ->
        evaluate_statements(Body, Env, Env1, _),
        evaluate_while_loop(Cond, Body, Env1, NewEnv)
    ;
        NewEnv = Env
    ).

% Helper for for loop evaluation
evaluate_for_loop(Init, Limit, Body, Env, NewEnv) :-
    % Extract counter variable from Init statement
    Init = assign(CounterVar, _),
    % Get current counter value
    lookup_env(Env, CounterVar, CurrentValue),
    % Get limit value
    evaluate_expression(Limit, Env, LimitValue),
    % Check if we should continue looping
    (CurrentValue =< LimitValue ->
        % Execute loop body
        evaluate_statements(Body, Env, Env1, _),
        % Increment counter
        NewCounterValue is CurrentValue + 1,
        % Update environment with new counter value
        update_env(Env1, CounterVar, NewCounterValue, Env2),
        % Recursive call for next iteration
        evaluate_for_loop(Init, Limit, Body, Env2, NewEnv)
    ;
        % Loop completed
        NewEnv = Env
    ).

evaluate_expression(lt(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    evaluate_expression(Right, Env, RightValue),
    
    (number(LeftValue), number(RightValue) ->
        (LeftValue < RightValue -> Value = true ; Value = false)
    ;
        format('Error: Cannot compare non-numeric values~n'),
        fail
    ).

% evaluate_expression(+Expression, +Env, -Value)
% Evaluates an expression and returns its value.

% Ternary expression
evaluate_expression(ternary(Cond, TrueExpr, FalseExpr), Env, Value) :-
    evaluate_expression(Cond, Env, CondValue),
    (is_truthy(CondValue) ->
        evaluate_expression(TrueExpr, Env, Value)
    ;
        evaluate_expression(FalseExpr, Env, Value)
    ).

% Numeric literal
evaluate_expression(num(N), _, N).

% String literal
evaluate_expression(str(S), _, S).

% Boolean literal
evaluate_expression(bool(B), _, B).

% Variable reference
evaluate_expression(var(Id), Env, Value) :-
    lookup_env(Env, Id, Value).

% Not expression
evaluate_expression(not(Expr), Env, Value) :-
    evaluate_expression(Expr, Env, ExprValue),
    (is_truthy(ExprValue) -> Value = false ; Value = true).

% Binary operations
evaluate_expression(add(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    evaluate_expression(Right, Env, RightValue),
    Value is LeftValue + RightValue.

evaluate_expression(sub(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    evaluate_expression(Right, Env, RightValue),
    Value is LeftValue - RightValue.

evaluate_expression(mul(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    evaluate_expression(Right, Env, RightValue),
    Value is LeftValue * RightValue.

evaluate_expression(div(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    evaluate_expression(Right, Env, RightValue),
    Value is LeftValue / RightValue.

evaluate_expression(pow(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    evaluate_expression(Right, Env, RightValue),
    Value is LeftValue ** RightValue.

evaluate_expression(sqrt(Expr), Env, Value) :-
    evaluate_expression(Expr, Env, ExprValue),
    Value is sqrt(ExprValue).

evaluate_expression(fact(Expr), Env, Value) :-
    evaluate_expression(Expr, Env, ExprValue),
    factorial(ExprValue, Value).

% Logical operations
evaluate_expression(and(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    (is_truthy(LeftValue) ->
        evaluate_expression(Right, Env, RightValue),
        Value = RightValue
    ;
        Value = false
    ).

evaluate_expression(or(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    (is_truthy(LeftValue) ->
        Value = true
    ;
        evaluate_expression(Right, Env, RightValue),
        Value = RightValue
    ).

% Relational operations
evaluate_expression(eq(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    evaluate_expression(Right, Env, RightValue),
    (LeftValue =:= RightValue -> Value = true ; Value = false).

evaluate_expression(neq(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    evaluate_expression(Right, Env, RightValue),
    (LeftValue =\= RightValue -> Value = true ; Value = false).

evaluate_expression(gt(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    evaluate_expression(Right, Env, RightValue),
    (LeftValue > RightValue -> Value = true ; Value = false).

evaluate_expression(lt(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    evaluate_expression(Right, Env, RightValue),
    (number(LeftValue), number(RightValue) ->
        (LeftValue < RightValue -> Value = true ; Value = false)
    ;
        format('Error: Cannot compare non-numeric values~n'),
        fail
    ).

evaluate_expression(gte(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    evaluate_expression(Right, Env, RightValue),
    (LeftValue >= RightValue -> Value = true ; Value = false).

evaluate_expression(lte(Left, Right), Env, Value) :-
    evaluate_expression(Left, Env, LeftValue),
    evaluate_expression(Right, Env, RightValue),
    (LeftValue =< RightValue -> Value = true ; Value = false).

% Helpers

% is_truthy(+Value, -Bool)
% Determines if a value is considered "truthy" in the language.
is_truthy(false, false) :- !.
is_truthy(0, false) :- !.
is_truthy(_, true).

is_truthy(true).
is_truthy(N) :- number(N), N =\= 0.

% print_values to support file output ===
% print_values(+Values)
% Prints a list of values to console and/or file if specified
print_values(Values) :-
    % Always print to console
    print_values_to_console(Values),
    % Check if we should also print to file
    (output_file(FilePath) ->
        print_values_to_file(Values, FilePath)
    ;
        true
    ).

% print_values_to_console(+Values)
% Helper to print values to the console
print_values_to_console([]) :- nl.
print_values_to_console([Value|Rest]) :-
    write(Value),
    (Rest = [] -> true ; write(' ')),
    print_values_to_console(Rest).

% print_values_to_file(+Values, +FilePath)
% Helper to print values to the specified file
print_values_to_file(Values, FilePath) :-
    open(FilePath, append, Stream),
    print_values_to_stream(Values, Stream),
    close(Stream).

% print_values_to_stream(+Values, +Stream)
% Helper to print values to the given stream
print_values_to_stream([], Stream) :- nl(Stream).
print_values_to_stream([Value|Rest], Stream) :-
    write(Stream, Value),
    (Rest = [] -> true ; write(Stream, ' ')),
    print_values_to_stream(Rest, Stream).

% factorial(+N, -Result)
% Computes the factorial of N.
factorial(0, 1) :- !.
factorial(N, Result) :-
    N > 0,
    N1 is N - 1,
    factorial(N1, SubResult),
    Result is N * SubResult.

% Environment operations

% empty_env(-Env)
% Creates an empty environment.
empty_env([]).

% lookup_env(+Env, +Id, -Value)
% Looks up a variable in the environment.
lookup_env([], Id, _) :-
    format('Error: Variable ~w not defined~n', [Id]),
    fail.
lookup_env([(Id, Value)|_], Id, Value) :- !.
lookup_env([_|Rest], Id, Value) :-
    lookup_env(Rest, Id, Value).

% update_env(+Env, +Id, +Value, -NewEnv)
% Updates a variable in the environment or adds it if not present.
update_env([], Id, Value, [(Id, Value)]).
update_env([(Id, _)|Rest], Id, Value, [(Id, Value)|Rest]) :- !.
update_env([Binding|Rest], Id, Value, [Binding|NewRest]) :-
    update_env(Rest, Id, Value, NewRest).