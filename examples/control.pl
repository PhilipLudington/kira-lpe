% control.pl - Examples of cut, negation, and if-then-else
%
% This file demonstrates the control predicates implemented in Phase 6.1:
% - !/0 (cut) - Commits to current choice, prunes alternatives
% - \+/1 (negation as failure) - Succeeds if goal cannot be proven
% - ->/2 and ;/2 - If-then-else control flow

% =============================================================================
% Example 1: Cut for first-match-only semantics
% =============================================================================

% Facts about colors
color(red).
color(green).
color(blue).
color(yellow).

% Without cut: finds all colors
all_colors(X) :- color(X).

% With cut: finds only the first color
first_color(X) :- color(X), !.

% Example queries:
% ?- all_colors(X).     % Returns: red, green, blue, yellow (4 solutions)
% ?- first_color(X).    % Returns: red (1 solution only)

% =============================================================================
% Example 2: Cut for efficient if-then-else
% =============================================================================

% Absolute value using cut
abs(X, X) :- X >= 0, !.
abs(X, Y) :- Y is -X.

% Classification with cut (green cut - improves efficiency)
classify(X, negative) :- X < 0, !.
classify(0, zero) :- !.
classify(X, positive) :- X > 0.

% Example queries:
% ?- abs(-5, Y).        % Y = 5
% ?- classify(-10, C).  % C = negative
% ?- classify(0, C).    % C = zero
% ?- classify(42, C).   % C = positive

% =============================================================================
% Example 3: Cut to prevent unwanted backtracking
% =============================================================================

% Member that stops after finding first match
member_first(X, [X|_]) :- !.
member_first(X, [_|T]) :- member_first(X, T).

% Example queries:
% ?- member_first(2, [1,2,3,2,4]).  % Succeeds once, doesn't find second 2

% =============================================================================
% Example 4: Negation as Failure
% =============================================================================

% Knowledge base
mammal(dog).
mammal(cat).
mammal(human).
bird(eagle).
bird(sparrow).
fish(salmon).
fish(tuna).

% Define what is NOT a mammal using negation
not_mammal(X) :- \+ mammal(X).

% Safe delete: delete element from list, but only if it exists
safe_delete(X, List, Result) :-
    member(X, List),
    !,
    delete_helper(X, List, Result).
safe_delete(_, List, List) :-
    !.  % If not a member, return original list

delete_helper(_, [], []) :- !.
delete_helper(X, [X|T], T) :- !.  % Skip the element to delete
delete_helper(X, [H|T], [H|R]) :- delete_helper(X, T, R).

% Example queries:
% ?- not_mammal(eagle).     % Succeeds (eagle is not a mammal)
% ?- not_mammal(dog).       % Fails (dog is a mammal)
% ?- \+ fish(dog).          % Succeeds (dog is not a fish)

% =============================================================================
% Example 5: If-Then-Else
% =============================================================================

% Sign of a number
sign(X, positive) :- X > 0 -> true ; fail.
sign(X, negative) :- X < 0 -> true ; fail.
sign(0, zero).

% Alternative using if-then-else more directly
get_sign(X, Sign) :-
    (X > 0 -> Sign = positive
    ; X < 0 -> Sign = negative
    ; Sign = zero
    ).

% Maximum of two numbers
max(X, Y, X) :- X >= Y -> true ; fail.
max(X, Y, Y) :- X < Y.

% Safer max using if-then-else
safe_max(X, Y, Max) :-
    (X >= Y -> Max = X ; Max = Y).

% Example queries:
% ?- get_sign(5, S).    % S = positive
% ?- get_sign(-3, S).   % S = negative
% ?- get_sign(0, S).    % S = zero
% ?- safe_max(10, 20, M).  % M = 20

% =============================================================================
% Example 6: Combining Cut and Negation
% =============================================================================

% Check if list has no duplicates
no_duplicates([]) :- !.
no_duplicates([H|T]) :-
    \+ member(H, T),  % H should not be in T
    !,
    no_duplicates(T).

% Example queries:
% ?- no_duplicates([1, 2, 3]).    % Succeeds
% ?- no_duplicates([1, 2, 1]).    % Fails

% =============================================================================
% Example 7: Disjunction
% =============================================================================

% A value is "interesting" if it's either prime-looking or even
interesting(X) :- (X =:= 2 ; X =:= 3 ; X =:= 5 ; X =:= 7).
interesting(X) :- X > 0, 0 =:= X mod 2.

% Animal types
animal(dog).
animal(cat).
animal(eagle).
animal(salmon).

% Pet or wild
pet_or_wild(X, pet) :- (X = dog ; X = cat), !.
pet_or_wild(X, wild) :- animal(X).

% Example queries:
% ?- interesting(4).           % Succeeds (4 is even)
% ?- interesting(3).           % Succeeds (3 is prime-looking)
% ?- pet_or_wild(dog, Type).   % Type = pet
% ?- pet_or_wild(eagle, Type). % Type = wild
