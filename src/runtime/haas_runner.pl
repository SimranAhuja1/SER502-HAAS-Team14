% filepath: main/src/runtime/haas_runner.pl
% haas_runner.pl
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
                ( evaluate(AST, _) ->
                    true  % Do nothing after evaluation
                ; format("Error: Evaluation failed.~n"), fail )
            ; format("Error: Parsing failed.~n"), fail )
        ; format("Error: Tokenization failed.~n"), fail )
    ; format("Error: Unable to read file ~w.~n", [File]), fail ).

%% run_repl/0
% Starts an interactive REPL for HAAS.
run_repl :-
    format("Welcome to the HAAS REPL!~n"),
    format("Commands: 'teach;' for interactive tutorial, 'exit;' to quit~n~n"),
    repl_loop([]),
    halt.  % Exit cleanly after the REPL ends.

%% repl_loop(+Env)
% REPL loop that processes user input.
repl_loop(Env) :-
    write("> "),
    read_line_to_string(user_input, Input),
    ( Input = "exit;" ->
        format("Goodbye!~n", [])
    ; Input = "teach;" ->
        handle_teaching_mode,
        repl_loop(Env)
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

% Add these teaching mode predicates
show_teaching_menu :-
    format("~nHAAS Interactive Learning~n"),
    format("=====================~n"),
    format("1. Basic Syntax and Assignment~n"),
    format("2. Arithmetic Operations~n"),
    format("3. Boolean Logic~n"),
    format("4. Control Flow (if/while)~n"),
    format("5. Facts and Logic Blocks~n"),
    format("6. Exit Teaching Mode~n~n"),
    format("Choose a topic (1-6) or 'exit' to quit: ").

% Add teaching mode handler
handle_teaching_mode :-
    repeat,
    show_teaching_menu,
    read_line_to_string(user_input, Choice),
    (Choice = "6" ->
        format("Exiting tutorial mode...~n"), !
    ;
        teach_topic(Choice),
        format("~nPress Enter to return to menu...~n"),
        read_line_to_string(user_input, _),
        fail
    ).

% Helper to process teaching input with proper environment handling
process_teaching_input(Input, Env, NewEnv) :-
    (Input = "" ->
        format("~nSkipping to next step...~n"),
        NewEnv = Env
    ;
        tokenize(Input, Tokens),
        (parse_tokens(Tokens, AST) ->
            wrap_statement_as_program(AST, program(Statements)),
            (evaluate_statements(Statements, Env, TempEnv, Result) ->
                format("~nResult: ~w~n", [Result]),
                NewEnv = TempEnv
            ;
                format("~nEvaluation failed. Let's continue...~n"),
                NewEnv = Env
            )
        ;
            format("~nParsing failed. Let's continue...~n"),
            NewEnv = Env
        )
    ).

% Helper to wrap a statement in a program node
wrap_statement_as_program(program(Stmts), program(Stmts)) :- !.  % Already a program
wrap_statement_as_program(Stmt, program([Stmt])).  

% Add these interactive examples for other topics
teach_topic("1") :-
    format("~nBasic Syntax Tutorial~n"),
    format("=================~n~n"),
    
    evaluator:empty_env(Env0),
    
    % Interactive Assignment with environment tracking
    format("Try assigning a value to a variable:~n"),
    format("x := 42;~n> "),
    read_line_to_string(user_input, Input1),
    process_teaching_input(Input1, Env0, Env1),
    format("Environment after assignment: ~w~n", [Env1]),
    
    % Print Statement using updated environment
    format("~nNow try printing the variable:~n"),
    format("print(x);~n> "),
    read_line_to_string(user_input, Input2),
    process_teaching_input(Input2, Env1, Env2),
    
    % String Assignment using latest environment
    format("~nTry assigning a string:~n"),
    format("name := \"HAAS\";~n> "),
    read_line_to_string(user_input, Input3),
    process_teaching_input(Input3, Env2, _).
    
teach_topic("2") :-
    format("~nArithmetic Operations Tutorial~n"),
    format("========================~n~n"),
    
    evaluator:empty_env(Env0),
    
    % Basic Math
    format("Try a calculation:~n"),
    format("result := 10 + 5 * 2;~n> "),
    read_line_to_string(user_input, Input1),
    process_teaching_input(Input1, Env0, Env1),
    
    % Complex Expression
    format("~nTry a more complex expression:~n"),
    format("x := (20 - 5) / 3 + 2;~n> "),
    read_line_to_string(user_input, Input2),
    process_teaching_input(Input2, Env1, Env2),
    
    % Print Results
    format("~nPrint both results:~n"),
    format("print(result); print(x);~n> "),
    read_line_to_string(user_input, Input3),
    process_teaching_input(Input3, Env2, _).

teach_topic("5") :-
    format("~nFacts and Logic Blocks Tutorial~n"),
    format("==========================~n~n"),
    
    % Step 1: Defining Facts
    format("Step 1: Let's define some facts about people~n"),
    format("Try typing this:~n"),
    format("fact person(\"John\", 25);~n> "),
    read_line_to_string(user_input, Input1),
    process_teaching_input(Input1),
    
    % Step 2: More Facts
    format("~nStep 2: Add another fact~n"),
    format("Type:~n"),
    format("fact person(\"Alice\", 30);~n> "),
    read_line_to_string(user_input, Input2),
    process_teaching_input(Input2),
    
    % Step 3: Logic Block Query
    format("~nStep 3: Now let's query these facts using a logic block~n"),
    format("Try:~n"),
    format("logic { person(Name, Age) };~n> "),
    read_line_to_string(user_input, Input3),
    process_teaching_input(Input3),
    
    % Step 4: Complex Logic Rule
    format("~nStep 4: Let's create a more complex rule~n"),
    format("Define facts for parent relationship:~n"),
    format("fact parent(\"Bob\", \"John\");~n"),
    format("fact parent(\"John\", \"Mike\");~n"),
    format("Now create a grandparent rule:~n"),
    format("logic {~n"),
    format("  rule grandparent(X, Z) :- parent(X, Y), parent(Y, Z)~n"),
    format("};~n> "),
    read_line_to_string(user_input, Input4),
    process_teaching_input(Input4),
    
    % Practice Challenge
    format("~nPractice Challenge:~n"),
    format("Create your own facts and query them using logic blocks.~n"),
    format("For example: Define facts about books and their authors.~n> "),
    read_line_to_string(user_input, Input5),
    process_teaching_input(Input5).

% Add similar interactive tutorials for other topics...

:- initialization(main, main).