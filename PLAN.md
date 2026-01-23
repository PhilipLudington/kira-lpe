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
- [x] Define `Token` sum type with all variants
- [x] Define `LexerState` for position tracking
- [x] Define `LexError` for error reporting
- [x] Implement `tokenize` to convert string to token list
- [x] Handle atoms, variables, numbers, operators, punctuation
- [x] Handle quoted atoms and strings
- [x] Handle comments (% line comments)
- [x] Write tests for all token types

### 2.2 Parser (`logic/parser/parser.ki`)
- [x] Define `ParseError` type
- [x] Implement `parse_term` for single term
- [x] Implement `parse_compound` for functor(args)
- [x] Implement `parse_list` for [head|tail] syntax
- [x] Implement `parse_clause` for facts and rules
- [x] Implement `parse_goals` for comma-separated goals
- [x] Implement `parse_program` for multiple clauses
- [x] Handle operator precedence for expressions
- [x] Write tests: atoms, variables, compounds, lists, clauses, operators

### 2.3 Pretty Printer (`logic/printer.ki`)
- [x] Implement `term_to_string` with proper formatting
- [x] Handle list pretty-printing: `[1, 2, 3]` not `.(1, .(2, ...))`
- [x] Handle operator syntax: `X + Y` not `+(X, Y)`
- [x] Implement `clause_to_string`
- [x] Implement `substitution_to_string` (for user variables only)
- [x] Write tests for output formatting

### 2.4 File Loading (`logic/loader.ki`)
- [x] Implement `load_file` effect function
- [x] Parse file contents as program
- [x] Merge loaded clauses into existing program
- [x] Handle load errors gracefully
- [x] Write tests for file loading

### 2.5 Basic Builtins (`logic/builtins/control.ki`)
- [x] Define `BuiltinResult` type
- [x] Implement builtin dispatch in resolver
- [x] Implement `true` (always succeeds)
- [x] Implement `fail` / `false` (always fails)
- [x] Implement `=` (unification)
- [x] Implement `\=` (not unifiable)
- [x] Implement `==` (structural equality)
- [x] Implement `\==` (structural inequality)
- [x] Write tests for all basic builtins

### 2.6 Enhanced REPL
- [x] Integrate parser for query input
- [x] Support `[filename].` for consult
- [x] Support `listing.` to show all clauses
- [x] Support `halt.` to exit
- [x] Support `;` for next solution
- [x] Improve error messages with source location

---

## Phase 3: Arithmetic & Lists

### 3.1 Arithmetic Evaluation (`logic/builtins/arithmetic.ki`)
- [x] Define `ArithResult` type for evaluation results
- [x] Implement `eval_arith` to evaluate expressions
- [x] Handle `+`, `-`, `*`, `/`, `//`, `mod`, `^`
- [x] Handle unbound variable errors
- [x] Write tests for arithmetic evaluation

### 3.2 Arithmetic Builtins
- [x] Implement `is/2` (evaluate and unify)
- [x] Implement `</2`, `>/2`, `=</2`, `>=/2`
- [x] Implement `=:=/2` (arithmetic equality)
- [x] Implement `=\=/2` (arithmetic inequality)
- [x] Write tests: factorial, fibonacci

### 3.3 List Builtins (`logic/builtins/lists.ki`)
- [x] Implement `append/3`
- [x] Implement `member/2`
- [x] Implement `length/2`
- [x] Implement `reverse/2`
- [x] Implement `nth0/3`
- [x] Implement `last/2`
- [x] Write tests using standard list examples

---

## Phase 4: Meta-predicates

### 4.1 Type Checking (`logic/builtins/meta.ki`)
- [x] Implement `var/1`
- [x] Implement `nonvar/1`
- [x] Implement `atom/1`
- [x] Implement `number/1`
- [x] Implement `compound/1`
- [x] Implement `is_list/1`
- [x] Write tests for type predicates

### 4.2 Term Inspection
- [x] Implement `functor/3`
- [x] Implement `arg/3`
- [x] Implement `=../2` (univ)
- [x] Implement `copy_term/2`
- [x] Write tests for term inspection

### 4.3 Control Predicates
- [x] Implement `call/1`
- [x] Implement `;/2` (disjunction)
- [x] Write tests for control flow

---

## Phase 5: Polish

### 5.1 Error Handling
- [x] Define comprehensive error types
- [x] Add source location to parse errors
- [x] Add stack trace to runtime errors
- [x] Improve error messages throughout

### 5.2 REPL Improvements
- [x] Add `help.` command
- [x] Add `listing(pred/N).` for specific predicate
- [x] Better handling of multi-line input
- [x] Display query variables in original order

### 5.3 Additional List Predicates
- [x] Implement `msort/2`
- [x] Implement `sort/2`
- [x] Implement `select/3`
- [x] Implement `permutation/2`

### 5.4 Performance
- [x] Add first-argument indexing to clause lookup
- [x] Optimize substitution representation (documented; O(n) lookup is fundamental without hash maps)
- [x] Profile and optimize hot paths (removed redundant arity checks, documented optimizations)

---

## Phase 6: Advanced (Future/v2)

### 6.1 Cut and Negation
- [x] Implement `!` (cut)
- [x] Implement `\+` (negation as failure)
- [x] Implement `->` and if-then-else
- [x] Implement `;/2` (disjunction) with proper backtracking

### 6.2 Dynamic Predicates
- [x] Implement `assert/1` and `asserta/1`
- [x] Implement `retract/1`
- [x] Handle clause modification during execution

### 6.3 I/O Predicates
- [x] Implement `write/1`, `writeln/1`, `nl/0`
- [x] Implement `read/1`
- [x] Implement `see/1`, `seen/0`, `tell/1`, `told/0`

### 6.4 DCG Support
- [x] Parse `-->` rules
- [x] Transform DCG to regular clauses
- [x] Implement `phrase/2`, `phrase/3`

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
├── input.ki              # String helpers and input processing
├── error.ki
├── builtins/
│   ├── arithmetic.ki
│   ├── lists.ki
│   ├── sorting.ki        # Sorting predicates (msort, sort)
│   ├── meta.ki
│   ├── control.ki
│   ├── dynamic.ki
│   ├── io.ki
│   └── grammar.ki        # DCG builtins (phrase/2, phrase/3)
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
├── test_builtins.ki
├── test_lists.ki
├── test_sorting.ki       # Sorting predicate tests
├── test_arithmetic.ki
├── test_meta.ki
├── test_dynamic.ki
├── test_cut_negation.ki
├── test_io.ki            # I/O predicate tests
└── test_dcg.ki           # DCG parsing and transformation tests

examples/
├── family.pl
├── lists.pl
├── arithmetic.pl
├── puzzles.pl
└── grammar.pl            # DCG examples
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

### After Phase 6.1-6.2
- Use `!` (cut) to prune search
- Use `\+` for negation as failure
- Use `->` and `;` for if-then-else
- Use `assert/1` to add facts dynamically
- Use `retract/1` to remove facts
- Modify program during query execution

### After Phase 6.3
- Use `write/1` and `writeln/1` for output
- Use `nl` for newlines
- Use `read/1` to read terms from input
- Use `see/1`, `seen`, `tell/1`, `told` for stream control

### After Phase 6.4
- Parse DCG rules with `-->` operator
- Define grammars: `sentence --> noun_phrase, verb_phrase.`
- Use terminals: `det --> [the].`
- Use braced goals: `expr(V) --> [N], {V is N * 2}.`
- Call DCG rules with `phrase/2`: `phrase(sentence, [the, cat, sat]).`
- Get remainder with `phrase/3`: `phrase(np, [the, cat, ran], Rest).`

---

## Notes

- Keep the core (unification, resolution) pure; effects only in REPL and file I/O
- Use `Result[T, E]` for all fallible operations
- Follow Kira naming conventions: `snake_case` for functions, `PascalCase` for types
- Each module should have a corresponding test file
- Prioritize correctness over performance in Phase 1

## Code Organization

Files are kept under ~700 lines where practical for maintainability:

- **Sorting extracted**: `builtins/sorting.ki` contains msort/2, sort/2, and term comparison
  (extracted from lists.ki which was 1045 lines, now 683 lines)
- **Input utilities extracted**: `input.ki` contains string helpers and bracket balancing
  (extracted from repl.ki which was 1143 lines, now 1040 lines)
- **Test files split**: `test_sorting.ki` contains sorting tests
  (extracted from test_lists.ki which was 1396 lines, now 1140 lines)

Core modules (resolve.ki, parser.ki, lexer.ki, meta.ki) remain ~1000 lines as they are
cohesive units where splitting would add complexity without benefit.
