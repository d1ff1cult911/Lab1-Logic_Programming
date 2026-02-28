from pyswip import Prolog
import networkx as nx
import matplotlib.pyplot as plt
import os
from collections import defaultdict

# -------------------------------------------------
# Подключаем Prolog
# -------------------------------------------------

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
prolog_file = os.path.join(BASE_DIR, "family.pl")

prolog = Prolog()
prolog.consult(prolog_file)

# -------------------------------------------------
# Создаём граф
# -------------------------------------------------

G = nx.DiGraph()

# добавляем связи родитель -> ребёнок
for r in prolog.query("parent(X,Y)"):
    parent = str(r["X"])
    child = str(r["Y"])
    G.add_edge(parent, child)

# -------------------------------------------------
# Получаем поколения из Prolog
# -------------------------------------------------

generations = {}

for node in G.nodes():
    query = f"generation({node}, N)"
    result = list(prolog.query(query))
    if result:
        generations[node] = result[0]["N"]
    else:
        generations[node] = 0

# -------------------------------------------------
# Строим позиции узлов
# -------------------------------------------------

levels = defaultdict(list)

for person, gen in generations.items():
    levels[gen].append(person)

pos = {}

vertical_gap = 2
horizontal_gap = 2

for gen, persons in levels.items():
    for i, person in enumerate(persons):
        x = i * horizontal_gap
        y = -gen * vertical_gap
        pos[person] = (x, y)

# -------------------------------------------------
# Рисуем
# -------------------------------------------------

plt.figure(figsize=(12, 8))

nx.draw(
    G,
    pos,
    with_labels=True,
    node_size=2500,
    font_size=10,
    arrows=True
)

plt.title("Genealogical Tree (Prolog + Python)")
plt.axis("off")
plt.show()