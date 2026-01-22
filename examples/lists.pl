% lists.pl - List manipulation predicates
%
% Common list operations for testing list syntax parsing.

% append(List1, List2, Result) - concatenates two lists
append([], L, L).
append([H|T], L, [H|R]) :- append(T, L, R).

% member(Element, List) - checks if Element is in List
member(X, [X|_]).
member(X, [_|T]) :- member(X, T).

% length(List, N) - N is the length of List
length([], 0).
length([_|T], N) :- length(T, N1), N is N1 + 1.

% reverse(List, Reversed) - Reversed is List in reverse order
reverse(L, R) :- reverse_acc(L, [], R).
reverse_acc([], Acc, Acc).
reverse_acc([H|T], Acc, R) :- reverse_acc(T, [H|Acc], R).
