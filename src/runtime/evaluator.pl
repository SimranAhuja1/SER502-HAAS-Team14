% evaluator.pl
% Author: Harshavardhan Kuthadi
% Purpose: Semantic evaluator (runtime) for the HAAS language.
% Version: 1.0
% Date: 2025-04-08
%
% The evaluator processes an AST (abstract syntax tree) for a HAAS program and maintains an environment mapping 
% variable names to their evaluated values. This implementation covers basic arithmetic, assignment, printing,
% conditional (ternary) evaluation, and while loops.

:- module(evaluator, [eval_program/2, eval_statements/3]).  % Single module declaration

:- use_module(library(lists)).

%% eval_program(+AST, -FinalEnv)
% Evaluates the entire HAAS program represented as an AST.
% Example AST: program([assign(x, add(num(5), num(3))), print([var(x)])]).
eval_program(program(Statements), FinalEnv) :-
    eval_statements(Statements, [], FinalEnv).

%% eval_statements(+Statements, +Env, -FinalEnv)
% Evaluates a list of statements sequentially.
eval_statements([], Env, Env).
eval_statements([Stmt|Rest], Env, FinalEnv) :-
    eval_statement(Stmt, Env, Env1),
    eval_statements(Rest, Env1, FinalEnv).

%% eval_statement(+Stmt, +Env, -NewEnv)
% Evaluates individual statements.
%
% Assignment statement: assign(Id, Expr).
eval_statement(assign(Id, Expr), Env, NewEnv) :-
    eval_expr(Expr, Env, Value),
    update_env(Id, Value, Env, NewEnv).
    
% Print statement: print(ExprList).
eval_statement(print(ExprList), Env, Env) :-
    eval_expr_list(ExprList, Env, Values),
    format("Output: ~w~n", [Values]).

% Ternary conditional: ternary(Cond, TrueExpr, FalseExpr).
eval_statement(ternary(Cond, TrueExpr, FalseExpr), Env, Env) :-
    eval_expr(Cond, Env, CondValue),
    ( CondValue == true ->
        eval_expr(TrueExpr, Env, Result)
    ;   eval_expr(FalseExpr, Env, Result)
    ),
    format("Ternary result: ~w~n", [Result]).

% While loop: while(Cond, Body).
eval_statement(while(Cond, Body), Env, NewEnv) :-
    eval_expr(Cond, Env, CondValue),
    ( CondValue == true ->
         eval_statements(Body, Env, Env1),
         eval_statement(while(Cond, Body), Env1, NewEnv)
    ; NewEnv = Env
    ).

%% eval_expr_list(+ExprList, +Env, -Values)
% Evaluates a list of expressions.
eval_expr_list([], _, []).
eval_expr_list([E|Rest], Env, [Val|Vals]) :-
    eval_expr(E, Env, Val),
    eval_expr_list(Rest, Env, Vals).

%% eval_expr(+Expr, +Env, -Value)
% Evaluates an expression.
%
% Numeric literals.
eval_expr(num(N), _, N).

% Variable reference.
eval_expr(var(Id), Env, Value) :-
    lookup_env(Id, Env, Value).
% String literal.
eval_expr(str(S), _, S).
% Addition.
eval_expr(add(E1, E2), Env, Result) :-
    eval_expr(E1, Env, V1),
    eval_expr(E2, Env, V2),
    Result is V1 + V2.

% Subtraction.
eval_expr(sub(E1, E2), Env, Result) :-
    eval_expr(E1, Env, V1),
    eval_expr(E2, Env, V2),
    Result is V1 - V2.

% Multiplication.
eval_expr(mul(E1, E2), Env, Result) :-
    eval_expr(E1, Env, V1),
    eval_expr(E2, Env, V2),
    Result is V1 * V2.

% Division.
eval_expr(div(E1, E2), Env, Result) :-
    eval_expr(E1, Env, V1),
    eval_expr(E2, Env, V2),
    V2 =\= 0,  % Avoid division by zero.
    Result is V1 / V2.

% Exponentiation.
eval_expr(exp(E1, E2), Env, Result) :-
    eval_expr(E1, Env, V1),
    eval_expr(E2, Env, V2),
    Result is V1 ** V2.

% Square root.
eval_expr(sqrt(E), Env, Result) :-
    eval_expr(E, Env, V),
    Result is sqrt(V).

% Factorial.
eval_expr(fact(E), Env, Result) :-
    eval_expr(E, Env, N),
    factorial(N, Result).

% Greater than.
eval_expr(gt(E1, E2), Env, true) :-
    eval_expr(E1, Env, V1),
    eval_expr(E2, Env, V2),
    V1 > V2, !.
eval_expr(gt(_, _), _, false).

% Less than.
eval_expr(lt(E1, E2), Env, true) :-
    eval_expr(E1, Env, V1),
    eval_expr(E2, Env, V2),
    V1 < V2, !.
eval_expr(lt(_, _), _, false).

% Equality.
eval_expr(eq(E1, E2), Env, true) :-
    eval_expr(E1, Env, V1),
    eval_expr(E2, Env, V2),
    V1 =:= V2, !.
eval_expr(eq(_, _), _, false).

% Logical AND.
eval_expr(and(E1, E2), Env, true) :-
    eval_expr(E1, Env, true),
    eval_expr(E2, Env, true), !.
eval_expr(and(_, _), _, false).

% Logical OR.
eval_expr(or(E1, E2), Env, true) :-
    (eval_expr(E1, Env, true) ; eval_expr(E2, Env, true)), !.
eval_expr(or(_, _), _, false).

% Logical NOT.
eval_expr(not(E), Env, true) :-
    eval_expr(E, Env, false), !.
eval_expr(not(E), Env, false) :-
    eval_expr(E, Env, true), !.
% Ternary conditional expression.
eval_expr(ternary(Cond, TrueExpr, FalseExpr), Env, Value) :-
    eval_expr(Cond, Env, CondValue),
    ( CondValue == true ->
        eval_expr(TrueExpr, Env, Value)
    ;   eval_expr(FalseExpr, Env, Value)
    ).
%% factorial(+N, -Result)
% Recursive factorial calculation.
factorial(0, 1) :- !.
factorial(N, F) :-
    N > 0,
    N1 is N - 1,
    factorial(N1, F1),
    F is N * F1.

%% Environment Helpers

% lookup_env(+Id, +Env, -Value)
% Looks up variable Id in the environment.
lookup_env(Id, [Id-Value|_], Value) :- !.
lookup_env(Id, [_|Rest], Value) :-
    lookup_env(Id, Rest, Value).

% update_env(+Id, +Value, +Env, -NewEnv)
% Updates the variable in the environment. If it exists, replace the value; otherwise, add it.
update_env(Id, Value, Env, NewEnv) :-
    (   select(Id-_, Env, TempEnv)
    ->  NewEnv = [Id-Value|TempEnv]
    ;   NewEnv = [Id-Value|Env]
    ).
