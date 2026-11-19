-- Partie C : interrogation du modele objet Oracle

-- C1. Les 5 produits les plus sucres de chacun des 3 sous-types.

SELECT type_produit, code, nom, sugars
FROM (
    SELECT x.*,
           ROW_NUMBER() OVER (
               PARTITION BY type_produit
               ORDER BY sugars DESC, code ASC
           ) AS rang
    FROM (
        SELECT CASE
                   WHEN VALUE(p) IS OF (ONLY t_boisson) THEN 'BOISSON'
                   WHEN VALUE(p) IS OF (ONLY t_laitier) THEN 'LAITIER'
                   WHEN VALUE(p) IS OF (ONLY t_snack) THEN 'SNACK'
               END AS type_produit,
               p.code,
               p.nom,
               p.nutr('sugars') AS sugars
        FROM PRODUITS p
        WHERE VALUE(p) IS OF (ONLY t_boisson, ONLY t_laitier, ONLY t_snack)
          AND p.nutr('sugars') IS NOT NULL
    ) x
)
WHERE rang <= 5
ORDER BY type_produit, rang;


-- C2. Additifs presents dans plus de 5 % des produits NOVA 4.

SELECT a.COLUMN_VALUE AS additif,
       COUNT(DISTINCT p.code) AS nb_produits,
       ROUND(
           100 * COUNT(DISTINCT p.code) /
           (SELECT COUNT(*) FROM PRODUITS q WHERE q.nova = 4),
           2
       ) AS pourcentage
FROM PRODUITS p,
     TABLE(p.additifs) a
WHERE p.nova = 4
GROUP BY a.COLUMN_VALUE
HAVING COUNT(DISTINCT p.code) >
       0.05 * (SELECT COUNT(*) FROM PRODUITS q WHERE q.nova = 4)
ORDER BY pourcentage DESC, nb_produits DESC, additif ASC;


-- C3. Nombre de produits Nutri-Score A dont le sucre
-- depasse la moyenne des produits Nutri-Score D.

SELECT COUNT(*) AS nb_produits_a
FROM PRODUITS p
WHERE UPPER(p.nutriscore) = 'A'
  AND p.nutr('sugars') > (
      SELECT AVG(d.nutr('sugars'))
      FROM PRODUITS d
      WHERE UPPER(d.nutriscore) = 'D'
  );


-- C3. Afficher 10 exemples.

SELECT p.code,
       p.nom,
       p.nutr('sugars') AS sugars
FROM PRODUITS p
WHERE UPPER(p.nutriscore) = 'A'
  AND p.nutr('sugars') > (
      SELECT AVG(d.nutr('sugars'))
      FROM PRODUITS d
      WHERE UPPER(d.nutriscore) = 'D'
  )
ORDER BY sugars DESC, p.code ASC
FETCH FIRST 10 ROWS ONLY;


-- C4. Les 10 marques avec le plus de produits sans additif renseigne.
SELECT marque,
       COUNT(*) AS nb_sans_additif
FROM (
    SELECT TRIM(
               SUBSTR(
                   p.marques,
                   1,
                   INSTR(p.marques || ',', ',') - 1
               )
           ) AS marque
    FROM PRODUITS p
    WHERE NOT EXISTS (
        SELECT 1
        FROM TABLE(p.additifs) a
    )
)
WHERE marque IS NOT NULL
GROUP BY marque
ORDER BY nb_sans_additif DESC, marque ASC
FETCH FIRST 10 ROWS ONLY;


-- C5. Mediane du sel selon le type reel de l'objet.

SELECT groupe,
       MEDIAN(salt) AS mediane_sel
FROM (
    SELECT CASE
               WHEN VALUE(p) IS OF (ONLY t_boisson) THEN 'BOISSON'
               WHEN VALUE(p) IS OF (ONLY t_laitier) THEN 'LAITIER'
               WHEN VALUE(p) IS OF (ONLY t_snack) THEN 'SNACK'
               WHEN VALUE(p) IS OF (ONLY t_produit) THEN 'AUTRES'
           END AS groupe,
           p.nutr('salt') AS salt
    FROM PRODUITS p
)
WHERE groupe IS NOT NULL
  AND salt IS NOT NULL
GROUP BY groupe
ORDER BY groupe;
-------c6
SELECT CASE
           WHEN VALUE(p) IS OF (ONLY t_boisson) THEN 'BOISSON'
           WHEN VALUE(p) IS OF (ONLY t_laitier) THEN 'LAITIER'
           WHEN VALUE(p) IS OF (ONLY t_snack) THEN 'SNACK'
       END AS type_produit,
       p.code,
       p.nom,
       p.nutriscore,
       p.alerte() AS alerte_nutritionnelle
FROM PRODUITS p
WHERE VALUE(p) IS OF (
    ONLY t_boisson,
    ONLY t_laitier,
    ONLY t_snack
)
ORDER BY type_produit, p.code
FETCH FIRST 20 ROWS ONLY;
-----c7
SELECT p.code,
       p.nom,
       COUNT(*) AS nombre_nutriments,
       SUM(n.valeur) AS somme_valeurs
FROM PRODUITS p,
     TABLE(p.nutriments) n
WHERE n.valeur IS NOT NULL
GROUP BY p.code, p.nom
ORDER BY nombre_nutriments DESC, p.code ASC
FETCH FIRST 10 ROWS ONLY;

------c8
SELECT p.code,
       p.nom,
       p.nutriscore
FROM PRODUITS p
ORDER BY VALUE(p)
FETCH FIRST 20 ROWS ONLY;