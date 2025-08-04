# 🔧 MicroC Compiler

This repository contains a simplified C compiler implementation (microC) that performs lexical analysis, syntax parsing, and symbol table generation for a subset of the C programming language.

## 📋 Overview

The microC compiler is built using Flex (for lexical analysis) and Yacc/Bison (for syntax parsing). It processes input code written in the microC language, which is a subset of C with some modifications. The compiler performs the following tasks:

1. **🔍 Lexical Analysis**: Tokenizes the input code using Flex
2. **📝 Syntax Parsing**: Parses the tokens according to the microC grammar using Yacc
3. **📊 Symbol Table Generation**: Creates and maintains a symbol table to track variables, functions, and arrays

## 📁 Project Structure

The project consists of the following major components:

- `lex.l`: 🔤 The Flex file containing regular expressions and rules for tokenizing the input code
- `parse.y`: 📋 The Yacc file containing the grammar rules and actions for parsing
- `Makefile`: ⚙️ Build configuration for compiling and testing the project

## ✨ Features

The microC compiler supports the following language features:

- 🏷️ Basic data types: integer, float, char, bool, void
- 📦 Variable declarations and initializations
- 🔧 Function declarations and definitions
- 📚 Array declarations
- 🔄 Basic control structures (for loops)
- ➕➖✖️ Basic operators (arithmetic, relational, logical)
- 🗂️ Symbol table with scope tracking

## 🔧 Grammar Modifications from Reference Specification

The implementation contains several significant modifications from the original grammar specification:

### 1. 🏷️ Type Specifiers
- **➕ Added Types**: The grammar has been extended to include `float` and `bool` data types which weren't in the original grammar specification.

### 2. 📊 Expression Hierarchy
- **⚠️ Limited Operators**: The implemented grammar includes only a subset of operators for each level:
  - Only `<` for relational expressions (missing `>`, `<=`, `>=`)
  - Only `+` for additive expressions (missing `-`)
  - Only `*` for multiplicative expressions (missing `/`, `%`)
  - No unary operators in the grammar (missing `&`, `*`, `+`, `-`, `!`)
  - No conditional ternary operator (`?:`)

- **❌ Missing Expression Features**:
  - No pointer indirection (`->`)
  - Limited support for constants (only integers in primary expressions)
  - No support for parenthesized expressions in primary expressions

### 3. 📝 Statement Structure
- **🚫 No Selection Statements**: Despite `IF` and `ELSE` tokens being defined in the lexer, the grammar doesn't implement selection statements (if-else).

### 4. 🏗️ Block Structure
- **🔄 Different Delimiters**: Uses `begin` and `end` keywords as block delimiters instead of curly braces `{` and `}`.

### 5. 🔧 Function Definitions
- **📝 Simplified Structure**: The grammar simplifies function definitions by directly connecting the declarator to the compound statement without explicitly showing parameter declarations in the grammar rule.

### 6. 📋 Declaration Structure
- **📊 Multiple Declarations**: Uses `init_declarator_list` to allow multiple variables of the same type to be declared in one statement.

### 7. 🔍 Declarator Implementation
- **⚠️ Limited Pointer Support**: The grammar doesn't include pointer support in the declarator rule, even though unary operators like `*` are defined in the lexer.

### 8. ❌ Missing Implementations
- **🚫 Unused Tokens**: Many tokens defined in the lexer are not fully implemented in the grammar:
  - Selection statements (`if`, `else`)
  - Loop statements (`while`)
  - Various operators (`++`, `--`, `&&`, `||`, `==`, `!=`, etc.)
  - Floating-point, character, and string constants in expressions

## 🛠️ Building and Running

### 📋 Prerequisites

- GCC
- Flex
- Yacc/Bison
- Make

### 🔨 Build Commands

```bash
# Build the compiler
make

# Run tests
make test

# Clean build artifacts
make clean
```

### 🚀 Usage

Once compiled, you can run the compiler on microC source files:

```bash
./microc < your_code.mc
```

The compiler will output:
1. 📝 Grammar productions as it parses the code
2. 📊 A symbol table with details about all identified symbols

## 📊 Symbol Table Format

The symbol table output provides detailed information about all symbols encountered during parsing:

```
-------------- Symbol Table --------------
Name            Type            Data Type       Scope      Line       Array Size
--------------------------------------------------------------
...symbol entries will be displayed here...
--------------------------------------------------------------
```

Each entry includes:
- **🏷️ Name**: The identifier name
- **📁 Type**: "variable", "function", or "array"
- **🏷️ Data Type**: "integer", "float", "char", "bool", or "void"
- **🌐 Scope**: The lexical scope level (0 for global)
- **📍 Line**: The line number where the symbol was declared
- **📏 Array Size**: For arrays, shows the size; 0 for non-arrays

## 🏗️ Grammar Structure

The microC grammar follows a hierarchical structure:

1. **🌍 Translation Unit**: The top-level unit representing an entire program
2. **🌐 External Declarations**: Global declarations (functions and variables)
3. **🔧 Function Definitions**: Function implementations
4. **📦 Declarations**: Variable and array declarations
5. **📝 Statements**: Control structures and expressions
6. **📊 Expressions**: Hierarchical expression rules with appropriate precedence

## ⚠️ Error Handling

The compiler provides error messages for syntax errors, showing:
- 🚨 The nature of the error
- 📍 The line number where the error occurred

## ⚠️ Limitations

- 🎯 The current implementation is focused on parsing and symbol table generation rather than code generation
- ⚠️ Limited support for complex expressions and control structures compared to full C
- 🚫 No support for structs, unions, or complex types
- ⚠️ Limited pointer support
- 🚫 No support for multi-dimensional arrays
- ❌ No implementation of if-else statements despite token definitions
- 🚫 Many operators defined in the lexer aren't used in the grammar

## 💻 Example microC Code

```c
integer square(integer x) begin
    return x * x;
end

integer sum_array(integer arr) begin
    integer sum = 0;
    for (i = 0; i < 5; i = i + 1) begin
        sum = sum + arr[i];
    end
    return sum;
end

integer main() begin
    integer y;
    y= square(5);
    integer i;
    integer a[5];
    for (i = 0; i < 5; i = i + 1) begin
        a[i] = i;
    end
    integer x;
    x= sum_array(a);
    
    return 0;
end
```