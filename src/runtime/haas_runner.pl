% filepath: /Users/harshavardhankuthadi/Desktop/SER502-HAAS-Team14-main/src/runtime/haas_runner.pl
% haas_runner.pl
% Author: Your Name
% Purpose: Main driver for the HAAS language.
%          Reads a HAAS source file, tokenizes, parses into an AST, and evaluates the AST.
% Version: 1.3
% Date: 2025-04-08

:- use_module(library(readutil)).
:- use_module('../../src/compiler/tokenizer').  % Adjust path as needed.
:- use_module('../../src/compiler/parser').
:- use_module('evaluator').

%% main/0
% Main entry point: read file, tokenize, parse, and evaluate.
main :-
    current_prolog_flag(argv, Argv),
    format("Command-line arguments: ~w~n", [Argv]),  % Debugging output
    ( Argv = [File|_] ->
        ( read_file_to_string(File, Content, []) ->
            format("File content: ~s~n", [Content]),
            ( tokenize(Content, Tokens) ->
                format("Tokens: ~w~n", [Tokens]),
                ( parse_tokens(Tokens, AST) ->
                    format("AST: ~w~n", [AST]),
                    ( eval_program(AST, FinalEnv) ->
                        format("Final Environment: ~w~n", [FinalEnv])
                    ; format("Error: Evaluation failed.~n"), fail )
                ; format("Error: Parsing failed.~n"), fail )
            ; format("Error: Tokenization failed.~n"), fail )
        ; format("Error: Unable to read file ~w.~n", [File]), fail )
    ; format("Error: No input file provided.~n"), fail ).
:- initialization(main).