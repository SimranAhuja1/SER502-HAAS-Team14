% tokenizer.pl
% Version: 0.3

 
:- module(tokenizer, [tokenize/2]).
 
:- use_module(library(dcg/basics)).
 
%% tokenize(+Input, -Tokens)
% Converts an input string into a list of tokens.
tokenize(Input, Tokens) :-
    string_codes(Input, Codes),
    ( phrase(tokens(Tokens), Codes) ->
        true
    ;   format("Error: Tokenization failed for input: ~s~n", [Input]),
        fail
    ).
%% tokens(-Tokens)
% DCG that processes a list of tokens.
tokens([]) --> blanks, [].
tokens(Tokens) --> comment, !, tokens(Tokens).  % Skip comments
tokens([Token|Rest]) --> blanks, token(Token), !, tokens(Rest).
 
%% comment//0
% Skips a comment line starting with '#'.
comment --> "#", string(_), ("\n" | eos), !.
 
%% token(-Token)
% Recognizes individual tokens.
%
% Assignment operator: ":="
token(assign) --> ":=".
%
% Ternary operator: "?"
token(ternary) --> "?".
%
% Keyword: when
token(kw(when)) --> word("when").
%
% Arrow operator: "=>"
token(arrow) --> "=>".
%
% Keywords for if-then-else
token(kw(if)) --> word("if").
token(kw(then)) --> word("then").
token(kw(else)) --> word("else").
%
% Keywords for for loop
token(kw(for)) --> word("for").
token(kw(to)) --> word("to").
%
% Relational operators
token(op('>=')) --> ">=".  % Added greater than or equal operator
token(op('<=')) --> "<=".  % Added less than or equal operator
token(op('==')) --> "==".  % Added equality operator
token(op('!=')) --> "!=".
token(op('>'))  --> ">".
token(op('<'))  --> "<".
token(op('='))  --> "=".



%
% Parentheses
token(lparen) --> "(".
token(rparen) --> ")".
%
% Semicolon
token(semicolon) --> ";".
%
% Comma for expression lists
token(op(',')) --> ",".
%
% Arithmetic operators
token(op('+')) --> "+".
token(op('-')) --> "-".
token(op('*')) --> "*".
token(op('/')) --> "/".
token(op('^')) --> "^".
token(op('√')) --> "√".
token(op('!')) --> "!".
%
% Boolean literals
token(bool(true)) --> "true".
token(bool(false)) --> "false".
%
% Logical operators
token(op(and)) --> "and".
token(op(or)) --> "or".
token(op(not)) --> "not".
%
% Other keywords (e.g., while, do, end, if, else, print, logic, fact, rule)
token(kw(Word)) -->
    { member(Word, [while, do, end, if, else, print, logic, fact, rule, for, to]) },
    word(WordStr),
    { atom_string(Word, WordStr) }.
%
% Numeric tokens: supports integer or float.
token(num(N)) --> number(N).
%
% String literals (double-quoted)
token(str(S)) --> "\"", string_without("\"", Cs), "\"",{ string_codes(S, Cs) }.
 
  % Explicit keyword rules (add these before the identifier rule)
token(kw(while)) --> "while".
token(kw(do)) --> "do".
token(kw(end)) --> "end".
token(kw(if)) --> "if".
token(kw(else)) --> "else".
token(kw(print)) --> "print".
token(kw(when)) --> "when".
token(kw(logic)) --> "logic".
token(kw(fact)) --> "fact".
token(kw(rule)) --> "rule".

% Identifiers: start with a letter, followed by letters/digits/underscores.
token(id(Atom)) --> identifier(Atom).
 
%% identifier(-Atom)
% Parses an identifier: begins with a letter, followed by alphanumerics or underscore.
identifier(Atom) -->
    [C], { code_type(C, alpha) },
    identifier_rest(Cs),
    { atom_codes(Atom, [C|Cs]) }.
 
identifier_rest([C|Cs]) -->
    [C], { code_type(C, alnum) ; C = 95 },  % 95 = '_' code
    identifier_rest(Cs).
identifier_rest([]) --> [].
 
%% word(+Expected)
% Parses a specific keyword or word.
word(Expected) -->
    string_without(" \t\n()", Cs),
    { atom_codes(Expected, Cs) }.