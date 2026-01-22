# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Kira Logic Programming Engine (kira-lpe) is a Prolog-style logic programming interpreter implemented in Kira, a functional language with algebraic data types, pattern matching, and an effect system.

**Status**: Design phase - no implementation code exists yet. Follow PLAN.md to implement.

## Key Documents

- **DESIGN.md**: Complete language design with algorithms, data types, and examples
- **PLAN.md**: 6-phase implementation roadmap with detailed tasks
- **`.claude/rules/`**: Kira coding standards (naming, purity, error handling, etc.)

See `kira-toolkit/reference/REFERENCE.md` for Kira coding guidelines.

## Architecture

Core is pure functional; effects only at REPL/IO boundary:

```
logic/
├── term.ki            # Term ADT: Var, Atom, Num, Compound
├── substitution.ki    # Variable bindings
├── unify.ki           # Robinson's unification algorithm
├── clause.ki          # Clause = {head, body}
├── program.ki         # Knowledge base
├── resolve.ki         # SLD resolution with backtracking
├── printer.ki         # Pretty printing
├── loader.ki          # File loading (effect)
├── builtins/          # Built-in predicates
│   ├── arithmetic.ki  # is/2, comparisons
│   ├── lists.ki       # append, member, etc.
│   ├── meta.ki        # var, nonvar, functor
│   └── control.ki     # true, fail, =, \=
├── parser/
│   ├── lexer.ki       # Tokenization
│   ├── parser.ki      # Prolog syntax parser
│   └── syntax.ki      # AST types
└── repl.ki            # Interactive REPL (effect)
```

## Kira Language Essentials

**Explicit types required everywhere**:
```kira
let add: fn(i32, i32) -> i32 = fn(a: i32, b: i32) -> i32 {
    return a + b
}
```

**Pure by default; effects must be declared**:
```kira
// Pure function - cannot do IO
let process: fn(Data) -> Result = ...

// Effect function - can do IO
effect fn read_file(path: string) -> IO[Result[string, Error]] { ... }
```

**Pattern matching must be exhaustive**:
```kira
match opt {
    Some(x) => { ... }
    None => { ... }  // Required
}
```

**Error handling with Result**:
```kira
let result: Result[T, E] = operation()?  // Propagate errors with ?
```

## Key Conventions

- Types: `PascalCase` (Option, UserData)
- Functions/variables: `snake_case` (create_user, user_count)
- Constants: `UPPER_SNAKE_CASE`
- Booleans: `is_`, `has_`, `can_` prefix
- Max 4 function parameters; use config records for more

## Claude Code Commands

- `/kira-check` - Run build, tests, and validation
- `/kira-review` - Review code against Kira standards
- `/kira-safety` - Security-focused code review
- `/kira-init` - Create new Kira project

## Implementation Notes

- Lists are Compound terms: `[1,2,3]` = `Compound(".", [Num(1), ...])`
- Variables get renamed during resolution to avoid capture
- Occurs check enabled by default to prevent infinite terms
- First-argument indexing planned for Phase 5 performance optimization
