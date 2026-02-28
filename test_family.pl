% =====================================
% TESTS for Family Knowledge Base
% =====================================

:- consult('family.pl').

run_tests :-
    nl, write('===== BASIC RELATIONS ====='), nl,

    write('Parents of alex:'), nl,
    findall(X, parent(X, alex), P1),
    write(P1), nl,

    write('Mother of alex:'), nl,
    findall(X, mother(X, alex), M),
    write(M), nl,

    write('Father of alex:'), nl,
    findall(X, father(X, alex), F),
    write(F), nl,

    nl, write('===== SIBLINGS ====='), nl,
    findall(X, sibling(X, alex), S),
    write(S), nl,

    nl, write('===== GRANDPARENTS ====='), nl,
    findall(X, grandfather(X, alex), GF),
    write(GF), nl,

    findall(X, grandmother(X, alex), GM),
    write(GM), nl,

    nl, write('===== RECURSION ====='), nl,
    write('Ancestors of nikita:'), nl,
    findall(X, ancestor(X, nikita), A),
    write(A), nl,

    write('Descendants of ivan:'), nl,
    findall(X, descendant(X, ivan), D),
    write(D), nl,

    nl, write('===== COUSINS ====='), nl,
    findall(X, cousin(X, alex), C),
    write(C), nl,

    nl, write('===== ANALYSIS ====='), nl,
    generation(alex, G),
    write('Generation of alex = '), write(G), nl,

    common_ancestor(alex, nikita, CA),
    write('Common ancestor of alex and nikita = '),
    write(CA), nl,

    degree_of_relation(alex, nikita, Deg),
    write('Degree of relation alex-nikita = '),
    write(Deg), nl,

    nl, write('===== TEXT RELATION ====='), nl,
    relation_text(X, alex, Text),
    write(X), write(' -> '), write(Text), nl,

    nl, write('===== VALIDATION ====='), nl,
    (no_cycles -> write('No cycles OK') ; write('Cycle detected')), nl,

    write('===== TESTS FINISHED ====='), nl.