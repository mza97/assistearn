---
title: Les Jointures en SQL
labels: [SQL, Base de données]
---

# Les Jointures SQL (`INNER JOIN` & `LEFT JOIN`)

Les jointures permettent de combiner des lignes issues de plusieurs tables relationnelles à partir d'une condition de correspondance (généralement clé primaire / clé étrangère).

## 1. `INNER JOIN` : uniquement les correspondances exactes

`INNER JOIN` retourne seulement les enregistrements qui possèdent une correspondance dans les deux tables.

```sql
SELECT
    p.id AS project_id,
    p.name AS project_name,
    c.title AS course_title
FROM projects AS p
INNER JOIN courses AS c
    ON c.project_id = p.id
WHERE p.is_active = TRUE
ORDER BY p.name ASC, c.title ASC;
```

## 2. `LEFT JOIN` : conserver toutes les lignes de gauche

`LEFT JOIN` conserve toutes les lignes de la table de gauche (ici `projects`), même lorsqu'aucun cours n'est encore associé (les colonnes de droite valent alors `NULL`).

```sql
SELECT
    p.id AS project_id,
    p.name AS project_name,
    COUNT(c.id) AS total_courses
FROM projects AS p
LEFT JOIN courses AS c
    ON c.project_id = p.id
GROUP BY p.id, p.name
ORDER BY total_courses DESC, p.name ASC;
```

## 3. Bonnes pratiques de performance

- Créer un **index** sur les colonnes de clé étrangère (`courses.project_id`).
- Toujours qualifier les colonnes avec des alias explicites (`p.id`, `c.title`).
- Éviter `SELECT *` en production pour limiter les transferts mémoire et réseau.
