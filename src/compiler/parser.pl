% parser.pl

% Purpose: Parser for HAAS language using DCGs.
%          Converts a list of tokens into an Abstract Syntax Tree (AST).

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
    statement(Stmt), statements(Rest).

% Assignment statement: id ":=" Expression
statement(assign(Id, Expr)) -->
    [id(Id)], [assign], expression(Expr), [semicolon].

% Print statement: "print" "(" ExpressionList ")"
statement(print(ExprList)) -->
    [kw(print)], [lparen], expression_list(ExprList), [rparen], [semicolon].

% While loop: "while" Expression "do" Statements "end"
statement(while(Cond, Body)) -->
    [kw(while)],
    expression(Cond),
    [kw(do)],
    statements(Body),
    [kw(end)],
    [semicolon].

% If-then-else statement: "if" Expression "then" Statements ["else" Statements] "end"
statement(if(Cond, Then, Else)) -->
    [kw(if)], 
    expression(Cond),
    [kw(then)],
    statements(Then),
    [kw(else)],
    statements(Else),
    [kw(end)],
    [semicolon].

% If-then statement (without else): "if" Expression "then" Statements "end"
statement(if(Cond, Then, [])) -->
    [kw(if)],
    expression(Cond),
    [kw(then)],
    statements(Then),
    [kw(end)],
    [semicolon].

% For loop: "for" Assignment "to" Expression "do" Statements "end;"
statement(for(Init, Limit, Body)) -->
    [kw(for)], statement(Init), [kw(to)], expression(Limit), [kw(do)],
    statements(Body),
    [kw(end)], [semicolon].

% Expression list: one or more expressions separated by a comma.
expression_list([Expr]) --> expression(Expr).
expression_list([Expr|Rest]) -->
    expression(Expr), [op(',')], expression_list(Rest).

% Expression: supports addition, subtraction, and boolean logic.
expression(Expr) -->
    ternary_expression(Expr).
expression(Expr) -->
    simple_expression(Expr).
expression(Expr) -->
    bool_term(T), bool_rest(T, Expr).

% simple_expression: your existing expression logic
simple_expression(Expr) -->
    term(T), expression_rest(T, Expr).
% Ternary expression: "Condition ? when TrueExpr => FalseExpr"
ternary_expression(ternary(Cond, TrueExpr, FalseExpr)) -->
    simple_expression(Cond), [ternary], [kw(when)], simple_expression(TrueExpr), [arrow], simple_expression(FalseExpr).
expression_rest(Acc, Expr) -->
    add_op(Op), term(T),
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
rel_op(gte) --> [op('>=')].
rel_op(lte) --> [op('<=')].

% Addition and subtraction operators.
add_op(add) --> [op('+')].
add_op(sub) --> [op('-')].

% Boolean operations
bool_rest(Acc, Expr) -->
    bool_op(Op), bool_term(T),
    { NewAcc =.. [Op, Acc, T] },
    bool_rest(NewAcc, Expr).
bool_rest(Acc, Acc) --> [].

% Boolean operators
bool_op(and) --> [op(and)].
bool_op(or) --> [op(or)].

% Boolean term can be a negation or a factor
bool_term(not(E)) -->
    [op(not)], bool_term(E).
bool_term(E) -->
    factor(E).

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

% Number expression.
number_expr(num(N)) -->
    [num(N)].

% Variable expression.
variable_expr(var(Id)) -->
    [id(Id)].

% Boolean expression.
boolean_expr(bool(B)) -->
    [bool(B)].

% String expression
string_expr(str(S)) -->
    [str(S)].