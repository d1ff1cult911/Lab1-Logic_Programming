/* =====================================================
   ЛР1 — ГЕНЕАЛОГИЧЕСКОЕ ДЕРЕВО
   Полная версия (уровни 1–3)
   ===================================================== */

:- dynamic parent/2.
:- dynamic birth/2.

/* =====================================================
   БАЗА ЗНАНИЙ
   ===================================================== */

% ---------- Пол ----------
man(ivan).
man(petr).
man(sergey).
man(alex).
man(nikita).
man(dmitry).
man(oleg).

woman(olga).
woman(anna).
woman(maria).
woman(elena).
woman(irina).
woman(svetlana).
woman(kate).

% ---------- Родители ----------
parent(ivan, petr).
parent(olga, petr).

parent(ivan, maria).
parent(olga, maria).

parent(petr, alex).
parent(anna, alex).

parent(petr, elena).
parent(anna, elena).

parent(maria, nikita).
parent(sergey, nikita).

parent(maria, irina).
parent(sergey, irina).

parent(dmitry, anna).
parent(svetlana, anna).

parent(oleg, sergey).
parent(kate, sergey).

/* =====================================================
   УРОВЕНЬ 1 — БАЗОВЫЕ ОТНОШЕНИЯ
   ===================================================== */

mother(X,Y) :- parent(X,Y), woman(X).
father(X,Y) :- parent(X,Y), man(X).

sibling(X,Y) :-
    parent(Z,X),
    parent(Z,Y),
    X \= Y.

brother(X,Y) :- sibling(X,Y), man(X).
sister(X,Y) :- sibling(X,Y), woman(X).

grandfather(X,Y) :-
    parent(X,Z),
    parent(Z,Y),
    man(X).

grandmother(X,Y) :-
    parent(X,Z),
    parent(Z,Y),
    woman(X).

uncle(X,Y) :-
    brother(X,Z),
    parent(Z,Y).

aunt(X,Y) :-
    sister(X,Z),
    parent(Z,Y).

/* ---------- Рекурсия ---------- */

ancestor(X,Y) :- parent(X,Y).
ancestor(X,Y) :-
    parent(X,Z),
    ancestor(Z,Y).

descendant(X,Y) :-
    ancestor(Y,X).

/* ---------- Двоюродные ---------- */

cousin(X,Y) :-
    parent(P1,X),
    parent(P2,Y),
    sibling(P1,P2),
    X \= Y.

cousin_brother(X,Y) :- cousin(X,Y), man(X).
cousin_sister(X,Y) :- cousin(X,Y), woman(X).

/* ---------- Троюродные ---------- */

third_cousin(X,Y) :-
    parent(P1,X),
    parent(P2,Y),
    cousin(P1,P2),
    X \= Y.

third_cousin_sister(X,Y) :-
    third_cousin(X,Y),
    woman(X).

/* =====================================================
   УРОВЕНЬ 2 — АНАЛИТИКА
   ===================================================== */

% --- годы рождения (пример) ---
birth(ivan,1950).
birth(olga,1952).
birth(petr,1975).
birth(maria,1978).
birth(anna,1977).
birth(sergey,1974).
birth(alex,2000).
birth(elena,2003).
birth(nikita,2005).
birth(irina,2008).

/* ---- поколение ---- */

root(X) :-
    \+ parent(_,X).

generation(X,0) :- root(X).
generation(X,N) :-
    parent(P,X),
    generation(P,N1),
    N is N1 + 1.

/* ---- общий предок ---- */

common_ancestor(X,Y,A) :-
    ancestor(A,X),
    ancestor(A,Y).

/* ---------- граф родства ---------- */

related(X,Y) :- parent(X,Y).
related(X,Y) :- parent(Y,X).

path(X,Y,Path) :-
    path(X,Y,[X],RevPath),
    reverse(RevPath,Path).

path(X,Y,Visited,[Y|Visited]) :-
    related(X,Y).

path(X,Y,Visited,Path) :-
    related(X,Z),
    Z \= Y,
    \+ member(Z,Visited),
    path(Z,Y,[Z|Visited],Path).

degree_of_relation(X,Y,D) :-
    path(X,Y,P),
    length(P,L),
    D is L - 1.
/* ---- проверки БЗ ---- */

% нет циклов
no_cycles :-
    \+ (ancestor(X,X)).

% родитель старше ребёнка
valid_ages :-
    \+ (
        parent(P,C),
        birth(P,BP),
        birth(C,BC),
        BP >= BC
    ).

/* =====================================================
   УРОВЕНЬ 3 — ОТЧЁТЫ И ЭКСПОРТ
   ===================================================== */

/* ---- текстовое описание ---- */

/* ---------- текстовое описание ---------- */

relation_text(X,Y,Text) :-
    cousin_brother(X,Y), !,
    format(atom(Text),
        "~w — двоюродный брат ~w",
        [X,Y]).

relation_text(X,Y,Text) :-
    cousin_sister(X,Y), !,
    format(atom(Text),
        "~w — двоюродная сестра ~w",
        [X,Y]).

relation_text(X,Y,Text) :-
    grandfather(X,Y), !,
    format(atom(Text),
        "~w — дедушка ~w",
        [X,Y]).

relation_text(X,Y,Text) :-
    grandmother(X,Y), !,
    format(atom(Text),
        "~w — бабушка ~w",
        [X,Y]).
/* ---- экспорт GraphViz DOT ---- */

export_dot(File) :-
    open(File,write,S),
    write(S,'digraph family {\n'),
    forall(parent(P,C),
        format(S,'  "~w" -> "~w";\n',[P,C])),
    write(S,'}\n'),
    close(S).

/* ---- все пути родства ---- */

relation_path(X,Y,Path) :-
    path(X,Y,Path).