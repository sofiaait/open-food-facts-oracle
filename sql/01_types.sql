-- =====================================================================
-- 01_types.sql : partie A (collections, héritage, méthodes)
-- Ordre : élément -> collections -> type de base -> sous-types -> corps
-- Vérifier après exécution : SELECT name, type, line, text FROM user_errors;  (0 ligne)
-- =====================================================================

-- ---------- A.1 Collections ----------
-- Un nutriment : nom (ex. 'sugars') et valeur pour 100 g
CREATE TYPE t_nutriment AS OBJECT (
  nom    VARCHAR2(30 CHAR),
  valeur NUMBER
);
/
-- NESTED TABLE : nombre d'éléments non borné, stockée dans une table séparée,
-- adaptée aux requêtes qui déplient (TABLE(...)) et agrègent les nutriments.
CREATE TYPE t_nutriments AS TABLE OF t_nutriment;
/
-- VARRAY(30) : le sujet garantit au plus 30 additifs par produit (borne connue),
-- liste courte stockée avec le produit.
CREATE TYPE t_additifs AS VARRAY(30) OF VARCHAR2(200 CHAR);
/

-- ---------- A.2 / A.3 Type de base (NOT FINAL, instanciable) ----------
-- Pas d'attribut "famille" : la famille est portée par le TYPE de l'objet.
CREATE TYPE t_produit AS OBJECT (
  code              VARCHAR2(30 CHAR),
  nom               VARCHAR2(300 CHAR),
  marques           VARCHAR2(300 CHAR),
  quantite          VARCHAR2(100 CHAR),
  nutriscore        CHAR(1 CHAR),
  nova              NUMBER(1),
  categorie_precise VARCHAR2(200 CHAR),
  completude        NUMBER,
  nutriments        t_nutriments,
  additifs          t_additifs,
  -- valeur d'un nutriment à partir de son nom, NULL s'il est absent
  MEMBER FUNCTION nutr(p_nom VARCHAR2) RETURN NUMBER,
  -- court message d'alerte (ou NULL), redéfini dans les sous-types
  MEMBER FUNCTION alerte RETURN VARCHAR2,
  -- unique méthode de comparaison : MAP sur la teneur en sucre
  MAP MEMBER FUNCTION cle RETURN NUMBER
) NOT FINAL;
/

-- ---------- A.2 Les trois sous-types ----------
-- sucree = 'O' si sugars > 5 g / 100 g
CREATE TYPE t_boisson UNDER t_produit (
  sucree CHAR(1),
  OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2
);
/
-- allege = 'O' si fat < 3 g / 100 g
CREATE TYPE t_laitier UNDER t_produit (
  allege CHAR(1),
  OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2
);
/
-- sale = 'O' si salt > 1,5 g / 100 g
CREATE TYPE t_snack UNDER t_produit (
  sale CHAR(1),
  OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2
);
/

-- ---------- A.3 Corps des méthodes ----------
-- Seuils d'alerte : seuils "élevé" du feu tricolore de la FSA (Royaume-Uni)
--   sucres 22,5 g (11,25 g pour une boisson), AG saturés 5 g, sel 1,5 g / 100 g
CREATE OR REPLACE TYPE BODY t_produit AS

  MEMBER FUNCTION nutr(p_nom VARCHAR2) RETURN NUMBER IS
  BEGIN
    IF nutriments IS NOT NULL THEN
      FOR i IN 1 .. nutriments.COUNT LOOP
        IF nutriments(i).nom = p_nom THEN
          RETURN nutriments(i).valeur;
        END IF;
      END LOOP;
    END IF;
    RETURN NULL;                         -- nutriment absent
  END;

  MEMBER FUNCTION alerte RETURN VARCHAR2 IS
  BEGIN
    IF SELF.nutr('sugars') > 22.5 THEN
      RETURN 'Riche en sucre';
    END IF;
    RETURN NULL;
  END;

  MAP MEMBER FUNCTION cle RETURN NUMBER IS
  BEGIN
    RETURN SELF.nutr('sugars');          -- sugars est présent pour tous les produits
  END;

END;
/
CREATE OR REPLACE TYPE BODY t_boisson AS
  OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2 IS
  BEGIN
    IF SELF.nutr('sugars') > 11.25 THEN
      RETURN 'Boisson très sucrée';
    END IF;
    RETURN NULL;
  END;
END;
/
CREATE OR REPLACE TYPE BODY t_laitier AS
  OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2 IS
  BEGIN
    -- saturated-fat peut manquer : NULL > 5 est faux, donc pas d'alerte
    IF SELF.nutr('saturated-fat') > 5 THEN
      RETURN 'Riche en graisses saturées';
    END IF;
    RETURN NULL;
  END;
END;
/
CREATE OR REPLACE TYPE BODY t_snack AS
  OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2 IS
  BEGIN
    IF SELF.nutr('salt') > 1.5 THEN
      RETURN 'Snack très salé';
    END IF;
    RETURN NULL;
  END;
END;
/
