% examples/grammar.pl - Example DCG (Definite Clause Grammar) Rules
%
% This file demonstrates the DCG support in the Kira Logic Programming Engine.
% DCG rules use --> to define grammar rules that are automatically transformed
% into regular Prolog clauses with difference list arguments.

% -----------------------------------------------------------------------------
% Simple Token Grammar
% -----------------------------------------------------------------------------

% A simple language: "the cat sat" or "a dog ran"

% sentence --> noun_phrase, verb_phrase.
sentence --> noun_phrase, verb_phrase.

% noun_phrase --> determiner, noun.
noun_phrase --> determiner, noun.

% verb_phrase --> verb.
verb_phrase --> verb.

% Terminals
determiner --> [the].
determiner --> [a].

noun --> [cat].
noun --> [dog].
noun --> [mouse].

verb --> [sat].
verb --> [ran].
verb --> [ate].

% -----------------------------------------------------------------------------
% Grammar with Arguments
% -----------------------------------------------------------------------------

% Passing information through the parse tree
% expr(Value) parses an expression and returns its value

expr(V) --> term(V).
expr(V) --> term(V1), [+], expr(V2), {V is V1 + V2}.

term(V) --> factor(V).
term(V) --> factor(V1), [*], term(V2), {V is V1 * V2}.

factor(V) --> [V], {number(V)}.
factor(V) --> ['('], expr(V), [')'].

% -----------------------------------------------------------------------------
% Recognizing Lists
% -----------------------------------------------------------------------------

% Accept any list of 'a' atoms
a_list --> [].
a_list --> [a], a_list.

% Accept balanced parentheses
balanced --> [].
balanced --> ['('], balanced, [')'], balanced.

% -----------------------------------------------------------------------------
% Using Braced Goals
% -----------------------------------------------------------------------------

% Count elements while parsing
count_items(0) --> [].
count_items(N) --> [_], count_items(M), {N is M + 1}.

% Parse with side effects (for debugging)
traced_item(X) --> [X], {write('Parsed: '), write(X), nl}.

% -----------------------------------------------------------------------------
% Example Queries
% -----------------------------------------------------------------------------
%
% ?- phrase(sentence, [the, cat, sat]).
% true.
%
% ?- phrase(sentence, [a, dog, ran]).
% true.
%
% ?- phrase(sentence, X).
% X = [the, cat, sat] ;
% X = [the, cat, ran] ;
% ... (enumerates all valid sentences)
%
% ?- phrase(a_list, [a, a, a]).
% true.
%
% ?- phrase(count_items(N), [x, y, z]).
% N = 3.
%
% ?- phrase(balanced, ['(', '(', ')', ')']).
% true.
%
% ?- phrase(sentence, [the, cat, sat, on], Rest).
% Rest = [on].
