% family.pl - Family relationships knowledge base
%
% This file defines parent relationships and derived predicates
% for grandparent and ancestor queries.

% Facts: parent(Parent, Child)
parent(tom, bob).
parent(tom, liz).
parent(bob, ann).
parent(bob, pat).
parent(pat, jim).

% Rules: grandparent(Grandparent, Grandchild)
grandparent(X, Z) :- parent(X, Y), parent(Y, Z).

% Rules: ancestor(Ancestor, Descendant)
ancestor(X, Y) :- parent(X, Y).
ancestor(X, Z) :- parent(X, Y), ancestor(Y, Z).
