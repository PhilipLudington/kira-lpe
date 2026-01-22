# Kira Logic Programming Engine - Implementation Plan

A Prolog-style logic programming interpreter in Kira.

---

## Phase 1: Core Engine

### 1.1 Term ADT (`logic/term.ki`)
- [x] Define `Term` sum type with variants: `Var`, `Atom`, `Num`, `Compound`
- [x] Implement `term_equals` for structural equality
- [x] Implement `term_to_string` for debugging
- [x] Implement list helpers: `list_to_term`, `term_to_list`, `is_list`
- [x] Write tests for all term operations

### 1.2 Substitution (`logic/substitution.ki`)
- [x] Define `Binding` record type
- [x] Define `Substitution` as `List[Binding]`
- [x] Implement `empty_subst` constructor
- [x] Implement `lookup` to find variable binding
- [x] Implement `bind` to add new binding
- [x] Implement `walk` to chase variable chains
- [x] Implement `apply` to substitute variables in a term
- [x] Implement `compose` for substitution composition
- [x] Write tests for substitution operations

### 1.3 Unification (`logic/unify.ki`)
- [x] Implement `occurs_check` to detect infinite terms
- [x] Implement `unify` for two terms under a substitution
- [x] Implement `unify_list` for parallel list unification
- [x] Write tests: identical terms, variable binding, compound terms, failure cases, occurs check

### 1.4 Clause and Program (`logic/clause.ki`, `logic/program.ki`)
- [x] Define `Clause` record with `head` and `body`
- [x] Define `PredicateKey` record with `name` and `arity`
- [x] Define `Program` record with clause list
- [x] Implement `empty_program` constructor
- [x] Implement `add_clause` to extend program
- [x] Implement `matching_clauses` to find clauses by predicate
- [x] Implement `rename_variables` for fresh variable generation
- [x] Write tests for clause operations

### 1.5 Resolution (`logic/resolve.ki`)
- [x] Define `Goal` type alias
- [x] Define `Goals` as `List[Goal]`
- [x] Define `ChoicePoint` record for backtracking state
- [x] Define `SearchState` as `List[ChoicePoint]`
- [x] Define `QueryResult` sum type: `Success`, `Failure`, `Error`
- [x] Implement `initial_state` to start a query
- [x] Implement `resolve_step` for single resolution step
- [x] Implement `prove` to find first solution
- [x] Implement `next_solution` to get next solution from state
- [x] Write tests: simple facts, simple rules, recursive rules, backtracking

### 1.6 Simple REPL (`logic/repl.ki`)
- [x] Define `ReplState` record
- [x] Implement `parse_simple_query` (hardcoded term construction initially)
- [x] Implement `print_bindings` to display solutions
- [x] Implement `repl_loop` effect function
- [x] Implement `main` entry point
- [x] Test with hardcoded family database

---

## Phase 2: Usability

### 2.1 Lexer (`logic/parser/lexer.ki`)
- [ ] Define `Token` sum type with all variants
- [ ] Define `LexerState` for position tracking
- [ ] Define `LexError` for error reporting
- [ ] Implement `tokenize` to convert string to token list
- [ ] Handle atoms, variables, numbers, operators, punctuation
- [ ] Handle quoted atoms and strings
- [ ] Handle comments (% line comments)
- [ ] Write tests for all token types

### 2.2 Parser (`logic/parser/parser.ki`)
- [ ] Define `ParseError` type
- [ ] Implement `parse_term` for single term
- [ ] Implement `parse_compound` for functor(args)
- [ ] Implement `parse_list` for [head|tail] syntax
- [ ] Implement `parse_clause` for facts and rules
- [ ] Implement `parse_goals` for comma-separated goals
- [ ] Implement `parse_program` for multiple clauses
- [ ] Handle operator precedence for expressions
- [ ] Write tests: atoms, variables, compounds, lists, clauses, operators

### 2.3 Pretty Printer (`logic/printer.ki`)
- [ ] Implement `term_to_string` with proper formatting
- [ ] Handle list pretty-printing: `[1, 2, 3]` not `.(1, .(2, ...))`
- [ ] Handle operator syntax: `X + Y` not `+(X, Y)`
- [ ] Implement `clause_to_string`
- [ ] Implement `substitution_to_string` (for user variables only)
- [ ] Write tests for output formatting

### 2.4 File Loading (`logic/loader.ki`)
- [ ] Implement `load_file` effect function
- [ ] Parse file contents as program
- [ ] Merge loaded clauses into existing program
- [ ] Handle load errors gracefully
- [ ] Write tests for file loading

### 2.5 Basic Builtins (`logic/builtins/control.ki`)
- [ ] Define `BuiltinResult` type
- [ ] Implement builtin dispatch in resolver
- [ ] Implement `true` (always succeeds)
- [ ] Implement `fail` / `false` (always fails)
- [ ] Implement `=` (unification)
- [ ] Implement `\=` (not unifiable)
- [ ] Implement `==` (structural equality)
- [ ] Implement `\==` (structural inequality)
- [ ] Write tests for all basic builtins

### 2.6 Enhanced REPL
- [ ] Integrate parser for query input
- [ ] Support `[filename].` for consult
- [ ] Support `listing.` to show all clauses
- [ ] Support `halt.` to exit
- [ ] Support `;` for next solution
- [ ] Improve error messages with source location

---

## Phase 3: Arithmetic & Lists

### 3.1 Arithmetic Evaluation (`logic/builtins/arithmetic.ki`)
- [ ] Define `ArithExpr` type for parsed expressions
- [ ] Implement `parse_arith` to convert Term to ArithExpr
- [ ] Implement `eval_arith` to evaluate expressions
- [ ] Handle `+`, `-`, `*`, `/`, `//`, `mod`
- [ ] Handle unbound variable errors
- [ ] Write tests for arithmetic evaluation

### 3.2 Arithmetic Builtins
- [ ] Implement `is/2` (evaluate and unify)
- [ ] Implement `</2`, `>/2`, `=</2`, `>=/2`
- [ ] Implement `=:=/2` (arithmetic equality)
- [ ] Implement `=\=/2` (arithmetic inequality)
- [ ] Write tests: factorial, fibonacci

### 3.3 List Builtins (`logic/builtins/lists.ki`)
- [ ] Implement `append/3`
- [ ] Implement `member/2`
- [ ] Implement `length/2`
- [ ] Implement `reverse/2`
- [ ] Implement `nth0/3`
- [ ] Implement `last/2`
- [ ] Write tests using standard list examples

---

## Phase 4: Meta-predicates

### 4.1 Type Checking (`logic/builtins/meta.ki`)
- [ ] Implement `var/1`
- [ ] Implement `nonvar/1`
- [ ] Implement `atom/1`
- [ ] Implement `number/1`
- [ ] Implement `compound/1`
- [ ] Implement `is_list/1`
- [ ] Write tests for type predicates

### 4.2 Term Inspection
- [ ] Implement `functor/3`
- [ ] Implement `arg/3`
- [ ] Implement `=../2` (univ)
- [ ] Implement `copy_term/2`
- [ ] Write tests for term inspection

### 4.3 Control Predicates
- [ ] Implement `call/1`
- [ ] Implement `;/2` (disjunction)
- [ ] Write tests for control flow

---

## Phase 5: Polish

### 5.1 Error Handling
- [ ] Define comprehensive error types
- [ ] Add source location to parse errors
- [ ] Add stack trace to runtime errors
- [ ] Improve error messages throughout

### 5.2 REPL Improvements
- [ ] Add `help.` command
- [ ] Add `listing(pred/N).` for specific predicate
- [ ] Better handling of multi-line input
- [ ] Display query variables in original order

### 5.3 Additional List Predicates
- [ ] Implement `msort/2`
- [ ] Implement `sort/2`
- [ ] Implement `select/3`
- [ ] Implement `permutation/2`

### 5.4 Performance
- [ ] Add first-argument indexing to clause lookup
- [ ] Optimize substitution representation
- [ ] Profile and optimize hot paths

---

## Phase 6: Advanced (Future/v2)

### 6.1 Cut and Negation
- [ ] Implement `!` (cut)
- [ ] Implement `\+` (negation as failure)
- [ ] Implement `->` and if-then-else

### 6.2 Dynamic Predicates
- [ ] Implement `assert/1` and `asserta/1`
- [ ] Implement `retract/1`
- [ ] Handle clause modification during execution

### 6.3 I/O Predicates
- [ ] Implement `write/1`, `writeln/1`, `nl/0`
- [ ] Implement `read/1`
- [ ] Implement `see/1`, `seen/0`, `tell/1`, `told/0`

### 6.4 DCG Support
- [ ] Parse `-->` rules
- [ ] Transform DCG to regular clauses
- [ ] Implement `phrase/2`, `phrase/3`

---

## Directory Structure

```
logic/
├── term.ki
├── substitution.ki
├── unify.ki
├── clause.ki
├── program.ki
├── resolve.ki
├── printer.ki
├── loader.ki
├── builtins/
│   ├── arithmetic.ki
│   ├── lists.ki
│   ├── meta.ki
│   ├── control.ki
│   └── io.ki
├── parser/
│   ├── lexer.ki
│   ├── parser.ki
│   └── syntax.ki
└── repl.ki

tests/
├── test_term.ki
├── test_substitution.ki
├── test_unify.ki
├── test_resolve.ki
├── test_parser.ki
└── test_builtins.ki

examples/
├── family.pl
├── lists.pl
├── arithmetic.pl
└── puzzles.pl
```

---

## Testing Milestones

### After Phase 1
- Unify `foo(X, bar)` with `foo(1, Y)` -> `{X=1, Y=bar}`
- Prove `parent(tom, bob)` with fact database
- Backtrack through multiple solutions

### After Phase 2
- Parse and execute `?- parent(X, bob).`
- Load `family.pl` and query ancestors
- Pretty-print list results

### After Phase 3
- Compute `factorial(10, X)` -> `X = 3628800`
- Run `append([1,2], [3,4], X)` -> `X = [1,2,3,4]`
- Enumerate permutations

### After Phase 4
- Use `functor` to inspect terms
- Use `call` for higher-order predicates
- Use `copy_term` for meta-programming

---

## Notes

- Keep the core (unification, resolution) pure; effects only in REPL and file I/O
- Use `Result[T, E]` for all fallible operations
- Follow Kira naming conventions: `snake_case` for functions, `PascalCase` for types
- Each module should have a corresponding test file
- Prioritize correctness over performance in Phase 1
