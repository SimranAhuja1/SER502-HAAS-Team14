% filepath: /Users/harshavardhankuthadi/Desktop/SER502-HAAS-Team14-main/src/runtime/haas_runner.pl
% haas_runner.pl
% Author: Your Name
% Purpose: Main driver for the HAAS language with REPL support.
% Version: 1.5
% Date: 2025-04-29

:- use_module(library(readutil)).
:- use_module('../../src/compiler/tokenizer').  % Tokenizer module
:- use_module('../../src/compiler/parser').     % Parser module
:- use_module('evaluator').                     % Evaluator module

%% main/0
% Main entry point: run in file mode or REPL mode.
main :-
    current_prolog_flag(argv, Argv),
    ( Argv = [File|_] ->
        run_file(File)
    ; run_repl ).

%% run_file(+File)
% Reads a HAAS source file, tokenizes, parses, and evaluates it.
run_file(File) :-
    format("Running file: ~w~n", [File]),
    ( read_file_to_string(File, Content, []) ->
        ( tokenize(Content, Tokens) ->
            format("Tokens: ~w~n", [Tokens]),  % Debugging output
            ( parse_tokens(Tokens, AST) ->
                format("AST: ~w~n", [AST]),  % Debugging output
                ( evaluate(AST, FinalEnv) ->
                    format("Final Environment: ~w~n", [FinalEnv])
                ; format("Error: Evaluation failed.~n"), fail )
            ; format("Error: Parsing failed.~n"), fail )
        ; format("Error: Tokenization failed.~n"), fail )
    ; format("Error: Unable to read file ~w.~n", [File]), fail ).

%% run_repl/0
% Starts an interactive REPL for HAAS.
run_repl :-
    format("Welcome to the HAAS REPL! Type 'exit;' to quit.~n", []),
    repl_loop([]),
    halt.  % Exit cleanly after the REPL ends.

%% repl_loop(+Env)
% REPL loop that processes user input.
repl_loop(Env) :-
    write("> "),
    read_line_to_string(user_input, Input),
    ( Input = "exit;" ->
        format("Goodbye!~n", [])
    ; collect_input(Input, FullInput),
      ( tokenize(FullInput, Tokens) ->
            format("Tokens: ~w~n", [Tokens]),  % Debugging output
            ( parse_tokens(Tokens, program(Statements)) ->  % Extract statements from program/1
                format("AST: program(~w)~n", [Statements]),  % Debugging output
                ( evaluate_statements(Statements, Env, NewEnv, _) ->  % Pass only the statements
                    repl_loop(NewEnv)
                ; format("Error: Evaluation failed.~n"), repl_loop(Env) )
            ; format("Error: Parsing failed. Ensure your syntax is correct.~n"), repl_loop(Env) )
        ; format("Error: Tokenization failed. Check your input.~n"), repl_loop(Env) ) ).

%% collect_input(+Input, -FullInput)
% Collects multi-line input until a semicolon is found.
collect_input(Input, FullInput) :-
    ( sub_string(Input, _, 1, 0, ";") ->  % Check if input ends with a semicolon
        FullInput = Input
    ; write("| "),  % Prompt for additional input
      read_line_to_string(user_input, NextLine),
      string_concat(Input, NextLine, CombinedInput),
      collect_input(CombinedInput, FullInput) ).

:- initialization(main, main).