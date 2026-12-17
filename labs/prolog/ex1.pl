edge(a, b).
edge(b, c).
edge(a, d).
edge(d, e).
edge(c, a).

reachable(X, Y) :-
    edge(X, Y).
reachable(X, Y) :-
    edge(X, Z),
    reachable(Z, Y).