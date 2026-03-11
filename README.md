#HAAS Heuristic Algorithmic Analysis System Programming Language

- HAAS Programming Language 
- HAAS (Heuristic Algorithmic Analysis System) is a logic-driven programming language built using Prolog's Definite Clause Grammars (DCGs), designed for advanced mathematical computation and data manipulation. It combines Prolog's native pattern matching with enhanced numerical capabilities for algorithmic problem solving.

## System & Toolchain
https://github.com/SimranAhuja1/HAAS-Heuristic-Algorithmic-Analysis-System-Programming-Language/tree/main
- Supported Systems: MacOS/Linux (Ubuntu/Debian-based distributions)

## Core Components:
- SWI-Prolog 9.2+ (base implementation with DCGs)
- Flex 2.6.4 + Bison 3.8.2 (alternative parsing option)
- GNU Make 4.3 (build automation)
- GCC 12.3+ (for potential C extensions)
- Git 2.34+ (version control)

## Key Features

Type System:
Native support for int|float|bool|string
Automatic type coercion for mathematical operations

Operators:
Arithmetic: + - * / ^ √ !
Relational: > < = !=
Logical: and or not

Control Structures:
Ternary operator condition ? true-expr : false-expr
Nested if-elif-else branching
for and while loops with break/continue



# Single-line execution
./run_haas.sh data/samples/arithmetic.haa
## Implementation Architecture
```architecture
| Component         | Technology Stack                       |
|-------------------|--------------------------------------- |
| Lexical Analysis  | Prolog DCGs + Manual tokenization      |
| Syntax Parsing    | DCG-based recursive descent            |
| Intermediate Form | Abstract Syntax Tree (AST)             |
| Runtime           | SWI-Prolog semantic evaluator          |

```

## Repository Structure and Language Specification

```structure
├── src/
│   ├── compiler/        
│   │   ├── tokenizer.pl   # Lexical analysis and token generation
│   │   └── parser.pl      # DCG rules and AST generation
│   └── runtime/         
│       ├── evaluator.pl   # Expression evaluation and environment handling
│       └── haas_runner.pl # Main REPL and file execution handler
├── data/
│   └── samples/         
│       ├── arithmetic.haas # Basic arithmetic operations
│       ├── bool_logic.haas # Boolean expressions and logic
│       ├── if_test.haas    # Conditional statements
│       ├── looping.haas    # While and for loops
│       └── ternary.haas    # Ternary operations
├── docs/
│   ├── contribution.txt  # Team member roles and responsibilities
│   └── HAAS Language Grammar Specifications.pdf #Specs 
└── run_haas.sh          # Shell script for executing HAAS programs
```
## Language Specification

```prolog
% HAAS sample implementation
x := 5 + (3! * 2) ?
    when x > 10 => print("Matrix: ", x) :
    print("Quantum state invalid")

while λ < 10 do
    λ := λ + √(π^2)
    print(λ)
end
```
#   Run instruction using shell script run_haas.sh
- chmod +x run_haas.sh
- ./run_haas.sh <Sample File path>
- Example : 
``` 
./run_haas.sh data/samples/demo.haas 
```


# Haas File Output in Prolog

## Command Explanation

The following Prolog command processes a Haas program and directs its output to a file:

```prolog
?- read_file_to_string('data/samples/arithmetic.haas', Source, []), 
   tokenize(Source, Tokens), 
   parse_tokens(Tokens, AST), 
   set_output_file('output.txt'), 
   evaluate(AST, *), 
   clear_output_file.
```

This command allows you to run a Haas program within Prolog and capture its output in a text file rather than displaying it in the console.


# HAAS Language Guide

## Overview

This guide explains how to use the HAAS language implementation, including the enhanced output file functionality and interactive learning features. The HAAS interpreter provides both file execution and an interactive REPL with built-in tutorials.



## REPL Mode

### Launching the REPL

To start the interactive REPL (Read-Eval-Print Loop), simply run the script without any arguments:

```bash
./run_haas.sh
```

This will launch the HAAS REPL with the welcome message and provide access to all REPL features.

### Interactive Learning Modules

The REPL includes built-in interactive tutorials to help you learn HAAS. To access the teaching mode:

```
> teach;
```

This will present a menu of tutorial topics:
1. Basic Syntax and Assignment
2. Arithmetic Operations
3. Boolean Logic
4. Control Flow (if/while)
5. Facts and Logic Blocks
6. Exit Teaching Mode

Each tutorial provides step-by-step guidance with examples you can try directly in the REPL.

Youtube Video Presentation Link : https://www.youtube.com/watch?v=tINKwjqkrE0

