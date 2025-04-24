% filepath: /Users/harshavardhankuthadi/Desktop/SER502-HAAS-Team14-main/src/compiler/parser.pl
% parser.pl
% Author: Your Name
% Purpose: Parser for HAAS language using DCGs.
%          Converts a list of tokens into an Abstract Syntax Tree (AST).
% Version: 1.1
% Date: 2025-04-08

:- module(parser, [parse_tokens/2]).
:- use_module(library(dcg/basics)).
:- discontiguous factor/3.
%% parse_tokens(+Tokens, -AST)
% Given a list of Tokens (from the tokenizer), produce the AST.
parse_tokens(Tokens, AST) :-
    phrase(program(AST), Tokens).

%% DCG Rules

% A program is a sequence of statements.
program(program(Statements)) -->
    statements(Statements).

% Zero or more statements.
statements([]) --> [].
statements([Stmt|Rest]) -->
    statement(Stmt), [semicolon], statements(Rest).

% Assignment statement: id ":=" Expression
statement(assign(Id, Expr)) -->
    [id(Id)], [assign], expression(Expr).

% Print statement: "print" "(" ExpressionList ")"
statement(print(ExprList)) -->
    [kw(print)], [lparen], expression_list(ExprList), [rparen].

% Ternary conditional: Expression "?" "when" Expression "=>" Expression
statement(ternary(Cond, TrueExpr, FalseExpr)) -->
    expression(Cond), [ternary], [kw(when)],
    expression(TrueExpr), [arrow],
    expression(FalseExpr).

% While loop: "while" Expression "do" Statements "end"
statement(while(Cond, Body)) -->
    [kw(while)], expression(Cond), [kw(do)],
    statements(Body),
    [kw(end)].

% Expression list: one or more expressions separated by a comma.
expression_list([Expr]) --> expression(Expr).
expression_list([Expr|Rest]) -->
    expression(Expr), [op(',')], expression_list(Rest).

% Expression: supports addition, subtraction, and boolean logic.
% Expression: ternary conditional
expression(ternary(Cond, TrueExpr, FalseExpr)) -->
    simple_expression(Cond), [ternary], [kw(when)],
    expression(TrueExpr), [arrow],
    expression(FalseExpr).

% Fallback to normal expression
expression(Expr) -->
    simple_expression(Expr).

% simple_expression: your existing expression logic
simple_expression(Expr) -->
    term(T), expression_rest(T, Expr).

expression_rest(Acc, Expr) -->
    add_op(Op), term(T),
    { NewAcc =.. [Op, Acc, T] },
    expression_rest(NewAcc, Expr).
expression_rest(Acc, Expr) -->
    logical_op(Op), term(T),
    { NewAcc =.. [Op, Acc, T] },
    expression_rest(NewAcc, Expr).
expression_rest(Acc, Expr) -->
    rel_op(Op), term(T),
    { NewAcc =.. [Op, Acc, T] },
    expression_rest(NewAcc, Expr).
expression_rest(Acc, Acc) --> [].

% Relational operators.
rel_op(gt)  --> [op('>')].
rel_op(lt)  --> [op('<')].
rel_op(eq)  --> [op('=')].
rel_op(neq) --> [op('!=')].

% Addition and subtraction operators.
add_op(add) --> [op('+')].
add_op(sub) --> [op('-')].

% Logical operators.
logical_op(and) --> [op(and)].
logical_op(or) --> [op(or)].

% Term: supports multiplication, division, and boolean literals.
term(Expr) -->
    factor(F), term_rest(F, Expr).

term_rest(Acc, Expr) -->
    mul_op(Op), factor(F),
    { NewAcc =.. [Op, Acc, F] },
    term_rest(NewAcc, Expr).
term_rest(Acc, Acc) --> [].

% Multiplication and division operators.
mul_op(mul) --> [op('*')].
mul_op(div) --> [op('/')].


% Factor: a number, variable, boolean literal, or parenthesized expression.
factor(Expr) -->
    number_expr(Expr).
factor(Expr) -->
    variable_expr(Expr).
factor(Expr) -->
    boolean_expr(Expr).
factor(Expr) -->
    string_expr(Expr).
factor(Expr) -->
    [lparen], expression(Expr), [rparen].
factor(not(E)) -->
    [op(not)], factor(E).

% String expression.
string_expr(str(S)) -->
    [str(S)].
% Number expression.
number_expr(num(N)) -->
    [num(N)].

% Variable expression.
variable_expr(var(Id)) -->
    [id(Id)].

% Boolean expression.
boolean_expr(bool(B)) -->
    [bool(B)].
factor(not(E)) -->
    [op(not)], factor(E).