# Kira Logic Programming Engine Design

A Prolog-style logic programming interpreter implemented in Kira, showcasing ADTs, pattern matching, and the effect system.

---

## 1. Overview

### Goals
- Implement core Prolog semantics: unification, resolution, backtracking
- Pure functional core with effects only at REPL boundary
- Support for user-defined predicates, lists, arithmetic
- Interactive REPL with query mode
- File-based program loading

### Non-Goals (v1)
- Cut (`!`) and negation-as-failure (defer to v2)
- Tail-call optimization for deterministic predicates
- Module system for Prolog code
- Constraint logic programming (CLP)

---

## 2. Core Data Types

### 2.1 Terms

The fundamental data structure. Everything in Prolog is a term.

```kira
// A logic term - the core data type
type Term =
    | Var(string)                      // Logic variable: X, Y, _Temp
    | Atom(string)                     // Constant: foo, bar, 'hello world'
    | Num(i64)                         // Integer: 42, -7
    | Compound(string, List[Term])     // Structure: foo(X, bar, 3)

// Examples:
// - Var("X")                          represents X
// - Atom("alice")                     represents alice
// - Num(42)                           represents 42
// - Compound("likes", [Atom("alice"), Var("X")])  represents likes(alice, X)

// Special case: Lists are Compound terms with "." functor
// [1, 2, 3] = Compound(".", [Num(1), Compound(".", [Num(2), Compound(".", [Num(3), Atom("[]")])])])
// We'll provide helpers to construct/deconstruct lists
```

### 2.2 Clauses (Facts and Rules)

```kira
// A clause is either a fact or a rule
type Clause = {
    head: Term,           // The conclusion (must be Compound or Atom)
    body: List[Term]      // The conditions (empty for facts)
}

// Examples:
// fact: likes(alice, pizza).
//   => Clause { head: Compound("likes", [Atom("alice"), Atom("pizza")]), body: Nil }
//
// rule: grandparent(X, Z) :- parent(X, Y), parent(Y, Z).
//   => Clause {
//        head: Compound("grandparent", [Var("X"), Var("Z")]),
//        body: Cons(
//          Compound("parent", [Var("X"), Var("Y")]),
//          Cons(Compound("parent", [Var("Y"), Var("Z")]), Nil)
//        )
//      }
```

### 2.3 Substitution (Variable Bindings)

```kira
// A substitution maps variable names to terms
type Binding = {
    var_name: string,
    value: Term
}

type Substitution = List[Binding]

// Examples:
// { X -> alice, Y -> Compound("foo", [Var("Z")]) }
// => Cons(
//      Binding { var_name: "X", value: Atom("alice") },
//      Cons(Binding { var_name: "Y", value: Compound("foo", [Var("Z")]) }, Nil)
//    )
```

### 2.4 Goals and Search State

```kira
// A goal is a term to be proven
type Goal = Term

// A conjunction of goals still to prove
type Goals = List[Goal]

// A choice point for backtracking
type ChoicePoint = {
    goals: Goals,                    // Remaining goals at this point
    substitution: Substitution,      // Bindings so far
    clauses: List[Clause],           // Untried clauses for first goal
    clause_index: i64                // Which clause we're trying
}

// The search state - a stack of choice points
type SearchState = List[ChoicePoint]

// Result of attempting to prove a query
type QueryResult =
    | Success(Substitution)          // Found a solution
    | Failure                        // No (more) solutions
    | Error(string)                  // Runtime error
```

### 2.5 Program (Knowledge Base)

```kira
// A program is a collection of clauses, indexed by predicate
type PredicateKey = {
    name: string,
    arity: i64
}

type Program = {
    clauses: List[Clause],           // All clauses in order
    // Future: index by predicate for faster lookup
}
```

---

## 3. Core Algorithms

### 3.1 Substitution Operations

```kira
// Look up a variable in a substitution
fn lookup(subst: Substitution, var_name: string) -> Option[Term]

// Add a binding (does not check for conflicts)
fn bind(subst: Substitution, var_name: string, value: Term) -> Substitution

// Apply substitution to a term (chase variable bindings)
fn apply(subst: Substitution, term: Term) -> Term

// Compose two substitutions
fn compose(s1: Substitution, s2: Substitution) -> Substitution

// Walk a variable to its ultimate value (follow binding chain)
fn walk(subst: Substitution, term: Term) -> Term
```

### 3.2 Unification

The heart of logic programming - finding a substitution that makes two terms equal.

```kira
// Attempt to unify two terms under a substitution
// Returns updated substitution on success, None on failure
fn unify(t1: Term, t2: Term, subst: Substitution) -> Option[Substitution]

// Algorithm (Robinson's unification):
// 1. Walk both terms to resolve any bound variables
// 2. If both are identical atoms/numbers -> succeed with current subst
// 3. If one is an unbound variable -> bind it to the other (with occurs check)
// 4. If both are compounds with same functor/arity -> unify arguments pairwise
// 5. Otherwise -> fail
```

Pseudocode:
```kira
fn unify(t1: Term, t2: Term, subst: Substitution) -> Option[Substitution] {
    let t1_walked: Term = walk(subst, t1)
    let t2_walked: Term = walk(subst, t2)

    match (t1_walked, t2_walked) {
        // Identical terms
        (Atom(a1), Atom(a2)) if a1 == a2 => { return Some(subst) }
        (Num(n1), Num(n2)) if n1 == n2 => { return Some(subst) }

        // Variable bindings
        (Var(v), _) => {
            if occurs_check(v, t2_walked, subst) {
                return None  // Infinite term, fail
            }
            return Some(bind(subst, v, t2_walked))
        }
        (_, Var(v)) => {
            if occurs_check(v, t1_walked, subst) {
                return None
            }
            return Some(bind(subst, v, t1_walked))
        }

        // Compound terms
        (Compound(f1, args1), Compound(f2, args2)) => {
            if f1 != f2 { return None }
            if length(args1) != length(args2) { return None }
            return unify_list(args1, args2, subst)
        }

        // Everything else fails
        _ => { return None }
    }
}

fn unify_list(ts1: List[Term], ts2: List[Term], subst: Substitution) -> Option[Substitution] {
    match (ts1, ts2) {
        (Nil, Nil) => { return Some(subst) }
        (Cons(h1, t1), Cons(h2, t2)) => {
            match unify(h1, h2, subst) {
                None => { return None }
                Some(new_subst) => { return unify_list(t1, t2, new_subst) }
            }
        }
        _ => { return None }
    }
}

// Occurs check: prevent X = f(X) which creates infinite terms
fn occurs_check(var_name: string, term: Term, subst: Substitution) -> bool {
    let walked: Term = walk(subst, term)
    match walked {
        Var(v) => { return v == var_name }
        Atom(_) => { return false }
        Num(_) => { return false }
        Compound(_, args) => {
            return any(args, fn(arg: Term) -> bool {
                return occurs_check(var_name, arg, subst)
            })
        }
    }
}
```

### 3.3 Resolution (SLD Resolution)

Prove a goal by finding a matching clause and proving its body.

```kira
// Find all clauses whose head could unify with goal
fn matching_clauses(program: Program, goal: Goal) -> List[Clause]

// Rename variables in a clause to fresh names (avoid capture)
fn rename_variables(clause: Clause, counter: i64) -> (Clause, i64)

// One step of resolution
fn resolve_step(
    goal: Goal,
    goals: Goals,
    subst: Substitution,
    clause: Clause
) -> Option[(Goals, Substitution)]
```

### 3.4 Backtracking Search

```kira
// Main search loop - returns a lazy stream of solutions
type SolutionStream =
    | Done
    | Solution(Substitution, SearchState)  // Current solution + state for more

// Prove a query, returning first solution (if any)
fn prove(program: Program, query: Goals) -> QueryResult

// Get next solution from a search state
fn next_solution(program: Program, state: SearchState) -> (QueryResult, SearchState)

// Prove all goals, collecting all solutions
fn prove_all(program: Program, query: Goals) -> List[Substitution]
```

Search algorithm (depth-first with backtracking):

```
prove(program, query):
    state = initial_state(query)
    return search(program, state)

search(program, state):
    if state is empty:
        return Failure

    pop top choice point from state
    if goals are empty:
        return Success(substitution)  // Found a solution!

    take first goal G from goals
    for each clause C in program where head matches G:
        renamed_C = rename_variables(C)
        if unify(G, head(renamed_C), subst) succeeds with new_subst:
            new_goals = body(renamed_C) ++ rest_of_goals
            push choice point for remaining clauses
            recurse with new_goals, new_subst

    // No clause worked, backtrack
    return search(program, remaining_state)
```

---

## 4. Built-in Predicates

### 4.1 Arithmetic

```kira
type ArithExpr =
    | ANum(i64)
    | AVar(string)
    | AAdd(ArithExpr, ArithExpr)
    | ASub(ArithExpr, ArithExpr)
    | AMul(ArithExpr, ArithExpr)
    | ADiv(ArithExpr, ArithExpr)
    | AMod(ArithExpr, ArithExpr)

// Evaluate arithmetic expression under substitution
fn eval_arith(expr: Term, subst: Substitution) -> Result[i64, string]

// Built-ins:
// X is Expr       - evaluate Expr, unify with X
// X < Y           - arithmetic comparison
// X > Y
// X =< Y
// X >= Y
// X =:= Y         - arithmetic equality
// X =\= Y         - arithmetic inequality
```

### 4.2 Unification and Comparison

```kira
// X = Y           - unify X and Y
// X \= Y          - X and Y do not unify
// X == Y          - structural equality (no unification)
// X \== Y         - structural inequality
```

### 4.3 List Operations

```kira
// Represented as Compound(".", [Head, Tail]) with Atom("[]") as empty

// append(L1, L2, L3)  - L3 is L1 ++ L2
// member(X, L)        - X is an element of L
// length(L, N)        - N is the length of L
// reverse(L, R)       - R is L reversed
// nth0(N, L, X)       - X is the Nth element (0-indexed)
// last(L, X)          - X is the last element
// msort(L, S)         - S is L sorted (keeping duplicates)
// sort(L, S)          - S is L sorted (removing duplicates)
```

### 4.4 Control

```kira
// true              - always succeeds
// false / fail      - always fails
// call(G)           - prove G as a goal
// (G1, G2)          - conjunction (implicit in clause bodies)
// (G1 ; G2)         - disjunction

// Future (v2):
// !                 - cut (commit to current choice)
// \+ G              - negation as failure
// -> ; (if-then-else)
```

### 4.5 I/O (Effect Functions)

```kira
// write(X)          - print term X
// writeln(X)        - print term X with newline
// nl                - print newline
// read(X)           - read a term into X
```

### 4.6 Meta-predicates

```kira
// var(X)            - X is an unbound variable
// nonvar(X)         - X is not an unbound variable
// atom(X)           - X is an atom
// number(X)         - X is a number
// compound(X)       - X is a compound term
// functor(T, F, A)  - T has functor F and arity A
// arg(N, T, A)      - A is the Nth argument of T
// =..(T, L)         - univ: T =.. [F|Args]
// copy_term(T, C)   - C is a copy of T with fresh variables
```

---

## 5. Module Structure

```
logic/
├── term.kira           # Term ADT and basic operations
├── substitution.kira   # Substitution type and operations
├── unify.kira          # Unification algorithm
├── clause.kira         # Clause representation
├── program.kira        # Program/knowledge base
├── resolve.kira        # Resolution and search
├── builtins/
│   ├── arithmetic.kira # is/2, comparisons
│   ├── lists.kira      # append, member, etc.
│   ├── meta.kira       # var, nonvar, functor, etc.
│   ├── control.kira    # true, fail, call
│   └── io.kira         # write, read (effects)
├── parser/
│   ├── lexer.kira      # Tokenization
│   ├── parser.kira     # Term/clause parsing
│   └── syntax.kira     # AST types
├── printer.kira        # Pretty-printing terms
└── repl.kira           # Interactive loop (effects)
```

---

## 6. Parser Design

### 6.1 Lexer Tokens

```kira
type Token =
    | TokAtom(string)        // foo, 'hello world'
    | TokVar(string)         // X, Y, _Anon
    | TokNum(i64)            // 42, -7
    | TokString(string)      // "hello"
    | TokLParen              // (
    | TokRParen              // )
    | TokLBracket            // [
    | TokRBracket            // ]
    | TokComma               // ,
    | TokPipe                // |
    | TokDot                 // .
    | TokImplies             // :-
    | TokQuery               // ?-
    | TokIs                  // is
    | TokOp(string)          // +, -, *, /, <, >, =, etc.
    | TokEOF
```

### 6.2 Grammar (Simplified)

```
program     ::= clause*
clause      ::= term '.' | term ':-' goals '.'
goals       ::= goal (',' goal)*
goal        ::= term

term        ::= atom | var | number | compound | list | '(' term ')'
compound    ::= atom '(' args ')'
args        ::= term (',' term)*
list        ::= '[' ']' | '[' items ']' | '[' items '|' term ']'
items       ::= term (',' term)*

atom        ::= lowercase_word | quoted_atom
var         ::= uppercase_word | '_' word?
number      ::= integer
```

### 6.3 Operator Precedence

Standard Prolog operator precedence for expressions:
```
1200  :-  -->         (clause neck)
1100  ;   |           (disjunction)
1050  ->              (if-then)
1000  ,               (conjunction)
700   = \= == \== =.. is < > =< >= =:= =\=
500   + -
400   * / // mod
200   ^               (power)
```

---

## 7. REPL Design

### 7.1 Commands

```
?- query.           Execute a query, show first result
;                   Request next solution (after a query)
[file].             Load/consult a file
listing.            Show all clauses
listing(pred/N).    Show clauses for predicate
halt.               Exit REPL
help.               Show help
```

### 7.2 REPL Loop

```kira
type ReplState = {
    program: Program,
    search_state: Option[SearchState],  // For getting more solutions
    var_counter: i64                     // For fresh variable names
}

effect fn repl_loop(state: ReplState) -> IO[void] {
    std.io.print("?- ")
    let input: string = std.io.read_line()

    match parse_input(input) {
        Query(goals) => {
            let result: QueryResult = prove(state.program, goals)
            match result {
                Success(subst) => {
                    print_bindings(subst, goals)
                    std.io.print(" ")  // Wait for ; or Enter
                    // If user types ;, call next_solution
                }
                Failure => {
                    std.io.println("false.")
                }
                Error(msg) => {
                    std.io.println("Error: " + msg)
                }
            }
        }
        Consult(filename) => {
            // Load and parse file, add clauses to program
        }
        AddClause(clause) => {
            // Add clause to program
        }
        Command(cmd) => {
            // Handle special commands
        }
    }

    return repl_loop(state)  // Loop
}
```

### 7.3 Output Formatting

```kira
// Print variable bindings from a solution
// Only show user-visible variables (not renamed internal ones)
fn print_bindings(subst: Substitution, original_goals: Goals) -> string

// Example output:
// ?- append([1,2], [3,4], X).
// X = [1, 2, 3, 4].
//
// ?- member(X, [a,b,c]).
// X = a ;
// X = b ;
// X = c ;
// false.
```

---

## 8. Example Programs

### 8.1 Family Relationships

```prolog
% Facts
parent(tom, bob).
parent(tom, liz).
parent(bob, ann).
parent(bob, pat).
parent(pat, jim).

male(tom).
male(bob).
male(jim).
female(liz).
female(ann).
female(pat).

% Rules
father(X, Y) :- parent(X, Y), male(X).
mother(X, Y) :- parent(X, Y), female(X).
grandparent(X, Z) :- parent(X, Y), parent(Y, Z).
ancestor(X, Y) :- parent(X, Y).
ancestor(X, Y) :- parent(X, Z), ancestor(Z, Y).
sibling(X, Y) :- parent(P, X), parent(P, Y), X \== Y.
```

### 8.2 List Operations

```prolog
% Append
append([], L, L).
append([H|T], L, [H|R]) :- append(T, L, R).

% Reverse with accumulator
reverse(L, R) :- reverse_acc(L, [], R).
reverse_acc([], Acc, Acc).
reverse_acc([H|T], Acc, R) :- reverse_acc(T, [H|Acc], R).

% Length
length([], 0).
length([_|T], N) :- length(T, M), N is M + 1.

% Nth element (0-indexed)
nth0(0, [H|_], H).
nth0(N, [_|T], X) :- N > 0, M is N - 1, nth0(M, T, X).

% Permutation
permutation([], []).
permutation(L, [H|T]) :- select(H, L, R), permutation(R, T).

select(X, [X|T], T).
select(X, [H|T], [H|R]) :- select(X, T, R).
```

### 8.3 Arithmetic

```prolog
% Factorial
factorial(0, 1).
factorial(N, F) :-
    N > 0,
    M is N - 1,
    factorial(M, FM),
    F is N * FM.

% Fibonacci
fib(0, 0).
fib(1, 1).
fib(N, F) :-
    N > 1,
    N1 is N - 1,
    N2 is N - 2,
    fib(N1, F1),
    fib(N2, F2),
    F is F1 + F2.

% GCD
gcd(X, 0, X) :- X > 0.
gcd(X, Y, G) :- Y > 0, R is X mod Y, gcd(Y, R, G).
```

### 8.4 Classic Puzzles

```prolog
% Towers of Hanoi
hanoi(1, From, To, _, [[From, To]]).
hanoi(N, From, To, Via, Moves) :-
    N > 1,
    M is N - 1,
    hanoi(M, From, Via, To, Moves1),
    hanoi(M, Via, To, From, Moves2),
    append(Moves1, [[From, To]|Moves2], Moves).

% N-Queens (simplified)
queens(N, Qs) :-
    length(Qs, N),
    board(N, Board),
    permutation(Board, Qs),
    safe(Qs).

board(0, []).
board(N, [N|Ns]) :- N > 0, M is N - 1, board(M, Ns).

safe([]).
safe([Q|Qs]) :- safe(Qs), no_attack(Q, Qs, 1).

no_attack(_, [], _).
no_attack(Q, [Q1|Qs], D) :-
    Q1 - Q =\= D,
    Q - Q1 =\= D,
    D1 is D + 1,
    no_attack(Q, Qs, D1).
```

---

## 9. Implementation Phases

### Phase 1: Core Engine
- [ ] Term ADT and operations
- [ ] Substitution type
- [ ] Unification algorithm
- [ ] Basic resolution (no builtins)
- [ ] Simple REPL (query only)

### Phase 2: Usability
- [ ] Parser for Prolog syntax
- [ ] Pretty printer for terms
- [ ] File loading (consult)
- [ ] Basic builtins: true, fail, =, \=

### Phase 3: Arithmetic & Lists
- [ ] Arithmetic evaluation (is/2)
- [ ] Comparison operators
- [ ] List syntax and operations
- [ ] member, append, length, reverse

### Phase 4: Meta-predicates
- [ ] Type checking: var, atom, compound, etc.
- [ ] Term inspection: functor, arg, =..
- [ ] copy_term

### Phase 5: Polish
- [ ] Better error messages
- [ ] REPL improvements (history, multiline)
- [ ] More list predicates
- [ ] Performance: clause indexing

### Phase 6: Advanced (Future)
- [ ] Cut (!)
- [ ] Negation (\+)
- [ ] If-then-else (->)
- [ ] Assert/retract
- [ ] Definite clause grammars (DCG)

---

## 10. Testing Strategy

### Unit Tests
- Unification: various term combinations, occurs check
- Substitution: apply, compose, walk
- Resolution: simple facts, simple rules, recursive rules

### Integration Tests
- Classic programs: append, reverse, member
- Arithmetic: factorial, fibonacci
- Backtracking: permutations, N-queens

### Property Tests (if time permits)
- Unification is symmetric: unify(A,B) ≡ unify(B,A)
- Unification is idempotent: apply(s, apply(s, t)) ≡ apply(s, t)
- Resolution is sound: all solutions satisfy the query

---

## 11. Open Questions

1. **Occurs check**: Enable by default (safe) or disable (faster)?
   - Recommendation: Enable by default, add flag to disable

2. **Variable naming**: How to display renamed variables?
   - Recommendation: Track original names, only show user variables

3. **Error handling**: What errors can occur at runtime?
   - Type errors in arithmetic
   - Unbound variables in `is`
   - Stack overflow on infinite recursion
   - Recommendation: Use Result types throughout

4. **Clause indexing**: How much optimization?
   - Phase 1: Linear scan (simple)
   - Later: First-argument indexing (standard)

---

## Appendix: Kira-Specific Considerations

### Effect Boundaries
- Parser: Pure (string -> Result[AST, ParseError])
- Unification: Pure
- Resolution: Pure
- REPL: Effect (I/O)
- File loading: Effect (file I/O)

### Type Choices
- Use `List[T]` from stdlib for all sequences
- Use `Option[T]` for "maybe" results
- Use `Result[T, E]` for operations that can fail with info
- Records for structured data (Clause, ChoicePoint, etc.)
- Sum types for variants (Term, Token, QueryResult)

### Parallelism Opportunity
- `prove_all` could use `parallel_map` for independent subgoals
- Clause matching could be parallelized
- Note: Prolog semantics require specific ordering, so parallelism must preserve observable behavior
