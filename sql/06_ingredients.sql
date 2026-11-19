-- ---------- D.1 Modèle ----------
CREATE TYPE t_ingredient AS OBJECT (
  code        VARCHAR2(30 CHAR),   -- code-barres du produit  } clé primaire
  ing_no      NUMBER,              -- numéro du nœud          }
  parent_no   NUMBER,              -- gardé pour faciliter le chargement
  rang        NUMBER,
  tag         VARCHAR2(200 CHAR),
  texte       VARCHAR2(400 CHAR),
  pourcentage NUMBER,
  produit     REF t_produit,
  parent      REF t_ingredient
);
/


BEGIN
  EXECUTE IMMEDIATE '
    CREATE TABLE ingredients OF t_ingredient (
      PRIMARY KEY (code, ing_no),
      SCOPE FOR (produit) IS produits,
      SCOPE FOR (parent)  IS ingredients
    )';
END;
/

-- ---------- D.2 Chargement ----------
BEGIN
  INSERT INTO ingredients
  SELECT t_ingredient(
           s.code, s.ingredient_no, s.parent_no, s.rang, s.tag, s.texte,
           s.pourcentage_estime,
           (SELECT REF(p) FROM produits p WHERE p.code = s.code),
           NULL)
  FROM stg_ingredients s;
  DBMS_OUTPUT.PUT_LINE('ingrédients insérés : ' || SQL%ROWCOUNT);

  UPDATE ingredients i
  SET i.parent = (SELECT REF(pa)
                  FROM ingredients pa
                  WHERE pa.code = i.code
                    AND pa.ing_no = i.parent_no)
  WHERE i.parent_no IS NOT NULL;
  DBMS_OUTPUT.PUT_LINE('références parent mises à jour : ' || SQL%ROWCOUNT);

  COMMIT;
END;
/
COMMIT;

-- ---------- D.2 Contrôles ----------
SELECT (SELECT COUNT(*) FROM ingredients)                         AS nb_ingredients_objet,
       (SELECT COUNT(*) FROM stg_ingredients)                     AS nb_ingredients_stg,
       (SELECT COUNT(*) FROM ingredients i WHERE i.parent IS NULL) AS nb_sans_parent_objet,
       (SELECT COUNT(*) FROM stg_ingredients WHERE parent_no IS NULL) AS nb_sans_parent_stg
FROM dual;

SELECT COUNT(*) AS nb_parents_introuvables
FROM ingredients i
WHERE i.parent_no IS NOT NULL AND i.parent IS NULL;



SELECT MAX(LEVEL) AS profondeur_max
FROM ingredients i
START WITH i.parent IS NULL
CONNECT BY PRIOR i.code = i.code AND PRIOR REF(i) = i.parent;

WITH arbre AS (
  SELECT i.code, LEVEL AS niveau
  FROM ingredients i
  START WITH i.parent IS NULL
  CONNECT BY PRIOR i.code = i.code AND PRIOR REF(i) = i.parent
)
SELECT p.code, p.nom
FROM produits p
WHERE p.code IN (SELECT a.code FROM arbre a
                 WHERE a.niveau = (SELECT MAX(niveau) FROM arbre))
ORDER BY p.code;




SELECT COUNT(DISTINCT i.code) AS nb_produits_sucre_en_premier
FROM ingredients i
WHERE i.parent IS NULL AND i.rang = 1 AND i.tag = 'en:sugar';



SELECT nutriscore, COUNT(*) AS nb_produits
FROM (
  SELECT i.produit.nutriscore AS nutriscore
  FROM ingredients i
  WHERE i.parent IS NULL AND i.rang = 1 AND i.tag = 'en:sugar'
)
GROUP BY nutriscore
ORDER BY nutriscore;

SELECT LEVEL AS niveau,
       LPAD(' ', 4 * (LEVEL - 1)) || i.texte AS ingredient,
       i.tag,
       i.rang,
       i.parent.texte AS contenu_dans,
       i.produit.nom  AS produit
FROM ingredients i
START WITH i.parent IS NULL AND i.code = '0055712100142'
CONNECT BY PRIOR i.code = i.code AND PRIOR REF(i) = i.parent
ORDER SIBLINGS BY i.rang;



SELECT i.tag, COUNT(DISTINCT i.code) AS nb_produits
FROM ingredients i
WHERE i.tag IS NOT NULL
GROUP BY i.tag
ORDER BY nb_produits DESC, i.tag
FETCH FIRST 10 ROWS ONLY;