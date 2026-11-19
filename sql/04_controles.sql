-- ---------- B.1 Nombre de lignes des tables stg_* (comparer à donnees/SOURCE.md) ----------
SELECT 'stg_produits' AS table_stg, COUNT(*) AS nb_lignes FROM stg_produits
UNION ALL SELECT 'stg_nutriments',  COUNT(*) FROM stg_nutriments
UNION ALL SELECT 'stg_ingredients', COUNT(*) FROM stg_ingredients
UNION ALL SELECT 'stg_additifs',    COUNT(*) FROM stg_additifs
UNION ALL SELECT 'stg_allergenes',  COUNT(*) FROM stg_allergenes
UNION ALL SELECT 'stg_labels',      COUNT(*) FROM stg_labels
UNION ALL SELECT 'stg_categories',  COUNT(*) FROM stg_categories;

-- ---------- B.3 Contrôle 1 : nombre total de produits ----------
SELECT (SELECT COUNT(*) FROM produits)     AS nb_objets,
       (SELECT COUNT(*) FROM stg_produits) AS nb_stg_produits
FROM dual;

-- ---------- B.3 Contrôle 2 : nombre de produits par type (lu sur le type des objets) ----------
SELECT type_objet, COUNT(*) AS nb_produits
FROM (
  SELECT CASE
           WHEN VALUE(p) IS OF (ONLY t_produit) THEN '1. t_produit (instances propres)'
           WHEN VALUE(p) IS OF (t_boisson)      THEN '2. t_boisson'
           WHEN VALUE(p) IS OF (t_laitier)      THEN '3. t_laitier'
           WHEN VALUE(p) IS OF (t_snack)        THEN '4. t_snack'
         END AS type_objet
  FROM produits p
)
GROUP BY type_objet
ORDER BY type_objet;

-- Pour comparaison : familles dans stg_produits (VIANDE + AUTRE = instances propres de t_produit)
SELECT famille, COUNT(*) AS nb_produits
FROM stg_produits
GROUP BY famille
ORDER BY famille;

-- Attributs propres des sous-types, lus avec TREAT
SELECT SUM(CASE WHEN TREAT(VALUE(p) AS t_boisson).sucree = 'O' THEN 1 ELSE 0 END) AS boissons_sucrees,
       SUM(CASE WHEN TREAT(VALUE(p) AS t_laitier).allege = 'O' THEN 1 ELSE 0 END) AS laitiers_alleges,
       SUM(CASE WHEN TREAT(VALUE(p) AS t_snack).sale     = 'O' THEN 1 ELSE 0 END) AS snacks_sales
FROM produits p;

-- ---------- B.3 Contrôle 3 : produits sans nutriment 'fiber' ----------
SELECT COUNT(*) AS nb_sans_fiber_modele_objet
FROM produits p
WHERE NOT EXISTS (SELECT 1 FROM TABLE(p.nutriments) n WHERE n.nom = 'fiber');

-- même comptage en relationnel (contre-vérification)
SELECT COUNT(*) AS nb_sans_fiber_stg
FROM stg_produits s
WHERE NOT EXISTS (SELECT 1 FROM stg_nutriments n
                  WHERE n.code = s.code AND n.nutriment = 'fiber');

-- ---------- B.3 Contrôle 4 : nombre total d'éléments de chaque collection ----------
SELECT 'nutriments (NESTED TABLE)' AS collection,
       (SELECT COUNT(*) FROM produits p, TABLE(p.nutriments) n) AS nb_elements_objet,
       (SELECT COUNT(*) FROM stg_nutriments)                    AS nb_lignes_stg
FROM dual
UNION ALL
SELECT 'additifs (VARRAY)',
       (SELECT COUNT(*) FROM produits p, TABLE(p.additifs) a),
       (SELECT COUNT(*) FROM stg_additifs)
FROM dual;
