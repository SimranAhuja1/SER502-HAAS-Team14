# SER502-HAAS-Team14

- HAAS Programming Language 
- HAAS (Heuristic Algorithmic Analysis System) is a logic-driven programming language built using Prolog's Definite Clause Grammars (DCGs), designed for advanced mathematical computation and data manipulation. It combines Prolog's native pattern matching with enhanced numerical capabilities for algorithmic problem solving.

## System & Toolchain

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



## Build & Execution

bash
# Single-line build command
make haas_compile
# Single-line execution
./haas_runner samples/quantum_calc.haas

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
│   ├── compiler/        # DCG rules and AST generator
│   └── runtime/         # Evaluation predicates
├── data/
│   └── samples/         # 5+ test programs covering:
│       ├── bool_logic.haas
│       ├── matrix_ops.haas
│       └── nested_loops.haas
├── doc/
│   ├── spec.pdf         # Formal language specification
│   └── contribution.txt # Weekly updated roles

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
#   Run instruction for executing parser from the command line.
- Start the SWI-Prolog Interpreter : swipl
- Load the tokenizer and Parser Modules : [src/compiler/tokenizer]. [src/compiler/parser].
- Read the sample program : read_file_to_string('data/samples/bool_logic.haas', Content, [])

## To Tokenize
```
read_file_to_string('data/samples/bool_logic.haas', Content, []), string_codes(Content, Codes), tokenize(Codes, Tokens)
```

## To run and execute parser from command line
```
read_file_to_string('data/samples/bool_logic.haas', Content, []),   string_codes(Content, Codes),   tokenize(Codes, Tokens),   parse_tokens(Tokens, AST)
```
- Exit: halt
