# SER502-HAAS-Team14

## HAAS Programming Language
- **HAAS (Heuristic Algorithmic Analysis System)** is a logic-driven programming language built using Prolog's Definite Clause Grammars (DCGs), designed for advanced mathematical computation and data manipulation. 
- It combines Prolog's native pattern matching with enhanced numerical capabilities for algorithmic problem solving.

## System & Toolchain

### Supported Systems
- Linux (Ubuntu/Debian-based distributions)

### Core Components
- **SWI-Prolog 9.2+** (base implementation with DCGs)
- **Flex 2.6.4 + Bison 3.8.2** (alternative parsing option)
- **GNU Make 4.3** (build automation)
- **GCC 12.3+** (for potential C extensions)
- **Git 2.34+** (version control)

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
