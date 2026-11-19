-- =====================================================================
-- 01_types.sql - Partie A : collections, heritage et methodes objet
-- =====================================================================

-- A.1 - Un nutriment est represente par un nom et une valeur pour 100 g.
CREATE TYPE t_nutriment AS OBJECT (
    nom    VARCHAR2(50 CHAR),
    valeur NUMBER
);
/

-- Collection non bornee de nutriments.
CREATE TYPE t_nutriments AS TABLE OF t_nutriment;
/

-- Collection de 30 additifs au maximum.
CREATE TYPE t_additifs AS VARRAY(30) OF VARCHAR2(200 CHAR);
/

-- A.2 et A.3 - Type de base instanciable et extensible.
CREATE TYPE t_produit AS OBJECT (
    code              VARCHAR2(30 CHAR),
    nom               VARCHAR2(500 CHAR),
    marques           VARCHAR2(500 CHAR),
    quantite          VARCHAR2(200 CHAR),
    nutriscore        VARCHAR2(1 CHAR),
    nova              NUMBER(1),
    categorie_precise VARCHAR2(500 CHAR),
    completude        NUMBER,
    nutriments        t_nutriments,
    additifs          t_additifs,

    MEMBER FUNCTION nutr(p_nom VARCHAR2) RETURN NUMBER,
    MEMBER FUNCTION alerte RETURN VARCHAR2,
    MAP MEMBER FUNCTION cle RETURN NUMBER
) NOT FINAL;
/

-- Attribut propre : sucree = 'O' si sugars > 5 g/100 g.
CREATE TYPE t_boisson UNDER t_produit (
    sucree CHAR(1),
    OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2
);
/

-- Attribut propre : allege = 'O' si fat < 3 g/100 g.
CREATE TYPE t_laitier UNDER t_produit (
    allege CHAR(1),
    OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2
);
/

-- Attribut propre : sale = 'O' si salt > 1.5 g/100 g.
CREATE TYPE t_snack UNDER t_produit (
    sale CHAR(1),
    OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2
);
/

-- A.3 - Methodes du type de base.
CREATE OR REPLACE TYPE BODY t_produit AS
    MEMBER FUNCTION nutr(p_nom VARCHAR2) RETURN NUMBER IS
    BEGIN
        IF SELF.nutriments IS NOT NULL THEN
            FOR i IN 1 .. SELF.nutriments.COUNT LOOP
                IF LOWER(SELF.nutriments(i).nom) = LOWER(p_nom) THEN
                    RETURN SELF.nutriments(i).valeur;
                END IF;
            END LOOP;
        END IF;
        RETURN NULL;
    END nutr;

    MEMBER FUNCTION alerte RETURN VARCHAR2 IS
    BEGIN
        IF SELF.nutr('sugars') > 22.5 THEN
            RETURN 'Riche en sucre';
        END IF;
        RETURN NULL;
    END alerte;

    -- Comparaison des produits par leur teneur en sucres.
    -- Valeur de repli 0 si le nutriment est absent.
    MAP MEMBER FUNCTION cle RETURN NUMBER IS
    BEGIN
        RETURN NVL(SELF.nutr('sugars'), 0);
    END cle;
END;
/

-- Alerte propre aux boissons.
CREATE OR REPLACE TYPE BODY t_boisson AS
    OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2 IS
    BEGIN
        IF SELF.nutr('sugars') > 11.25 THEN
            RETURN 'Boisson tres sucree';