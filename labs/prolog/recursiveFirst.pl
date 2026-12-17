edge(a, b).
edge(b, c).
edge(a, d).
edge(d, e).

recursive_first(X, Y) :-
    edge(X, Z),
    recursive_first(Z, Y).
recursive_first(X, Y) :-
    edge(X, Y).