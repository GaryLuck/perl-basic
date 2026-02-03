# Tiny BASIC Interpreter

A simple BASIC interpreter written in Perl that supports integer arithmetic, variables, arrays, and control flow.

## Features

### Supported Statements

- **PRINT** - Print comma-separated values and string constants in quotes
  - Example: `PRINT "Hello", A, "World"`
  
- **LET** - Assign a value to a variable or array element
  - Example: `LET A = 10`
  - Example: `LET B[5] = A + 3`
  
- **GOTO** - Jump to a line number
  - Example: `GOTO 100`
  
- **IF...THEN** - Conditional execution
  - Example: `IF A > 10 THEN GOTO 200`
  - Example: `IF B = 0 THEN PRINT "Zero"`
  - Supported operators: `=`, `<>`, `<`, `>`, `<=`, `>=`
  
- **DIM** - Declare an array with a given size
  - Example: `DIM A[100]`
  
- **END** - End program execution

### Interpreter Commands

- **RUN** - Execute the program
- **LIST** - Display the program
- **NEW** - Clear the current program
- **LOAD filename** - Load a program from a file
- **SAVE filename** - Save the program to a file
- **QUIT** - Exit the interpreter

## Usage

### Running the Interpreter

```bash
chmod +x basic_interpreter.pl
./basic_interpreter.pl
```

### Writing a Program

Enter numbered lines to create a program:

```
> 10 PRINT "Hello World"
> 20 LET A = 42
> 30 PRINT "The answer is", A
> 40 END
```

### Executing Commands

```
> LIST          # Display the program
> RUN           # Execute the program
> SAVE test.bas # Save to file
> NEW           # Clear program
> LOAD test.bas # Load from file
> QUIT          # Exit
```

## Examples

### Example 1: Factorial Calculator

```basic
10 PRINT "Factorial Calculator"
20 LET A = 5
30 LET B = 1
40 LET C = A
50 IF C <= 1 THEN GOTO 90
60 LET B = B * C
70 LET C = C - 1
80 GOTO 50
90 PRINT "Factorial of", A, "is", B
100 END
```

### Example 2: Array Operations (Fibonacci)

```basic
10 PRINT "Fibonacci Sequence"
20 DIM A[10]
30 LET A[0] = 0
40 LET A[1] = 1
50 LET I = 2
60 IF I >= 10 THEN GOTO 100
70 LET A[I] = A[I-1] + A[I-2]
80 LET I = I + 1
90 GOTO 60
100 LET I = 0
110 IF I >= 10 THEN GOTO 150
120 PRINT A[I]
130 LET I = I + 1
140 GOTO 110
150 END
```

### Example 3: Conditional Logic

```basic
10 LET A = 15
20 IF A < 10 THEN PRINT "Small"
30 IF A >= 10 THEN PRINT "Medium or Large"
40 IF A > 20 THEN PRINT "Large"
50 END
```

## Variables and Data Types

- Variables: Single letters A-Z
- All variables are initialized to 0
- Only integer arithmetic is supported
- Arrays: Single letter names A-Z, declared with DIM

## Arithmetic Expressions

Supports standard arithmetic operators:
- Addition: `+`
- Subtraction: `-`
- Multiplication: `*`
- Division: `/`
- Parentheses for grouping: `()`

Example: `LET A = (B + 5) * 3 - C / 2`

## Notes

- Line numbers must be positive integers
- Statements are case-insensitive
- Division is integer division (truncated)
- Array indices are zero-based
- Variables and arrays are separate namespaces (A variable and A[] array can coexist)
