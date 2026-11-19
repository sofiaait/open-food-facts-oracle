CREATE TYPE t_nutriment AS OBJECT (
  nom    VARCHAR2(50 CHAR),
  valeur NUMBER
);
/
CREATE TYPE t_nutriments AS TABLE OF t_nutriment;
/
CREATE TYPE t_additifs AS VARRAY(30) OF VARCHAR2(200 CHAR);
/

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
  additifs          t_additifs
) NOT FINAL;
/

CREATE TYPE t_boisson UNDER t_produit (sucree CHAR(1));
/

CREATE TYPE t_laitier UNDER t_produit (allege CHAR(1));
/

CREATE TYPE t_snack UNDER t_produit (sale CHAR(1));
/

ALTER TYPE t_produit
ADD MEMBER FUNCTION nutr(p_nom VARCHAR2) RETURN NUMBER
CASCADE;

ALTER TYPE t_produit
ADD MEMBER FUNCTION alerte RETURN VARCHAR2
CASCADE;

ALTER TYPE t_produit
ADD MAP MEMBER FUNCTION cle RETURN NUMBER
CASCADE;

ALTER TYPE t_boisson
ADD OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2
CASCADE;

ALTER TYPE t_snack
ADD OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2
CASCADE;

CREATE OR REPLACE TYPE BODY t_produit AS

    MEMBER FUNCTION nutr(p_nom VARCHAR2)
    RETURN NUMBER IS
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

    MEMBER FUNCTION alerte
    RETURN VARCHAR2 IS
    BEGIN
        RETURN NULL;
    END alerte;

    MAP MEMBER FUNCTION cle
    RETURN NUMBER IS
    BEGIN
        RETURN NVL(SELF.nutr('energy-kcal'), 0);
    END cle;

END;
/

CREATE OR REPLACE TYPE BODY t_boisson AS

    OVERRIDING MEMBER FUNCTION alerte
    RETURN VARCHAR2 IS
    BEGIN
        IF SELF.nutr('sugars') > 10 THEN
            RETURN 'Boisson tres sucree';
        END IF;

        RETURN NULL;
    END alerte;

END;
/

CREATE OR REPLACE TYPE BODY t_snack AS

    OVERRIDING MEMBER FUNCTION alerte
    RETURN VARCHAR2 IS
    BEGIN
        IF SELF.nutr('salt') > 1.5 THEN
            RETURN 'Snack trop sale';
        END IF;

        RETURN NULL;
    END alerte;

END;
/

CREATE TABLE produit OF t_produit (
    CONSTRAINT pk_produit PRIMARY KEY (code),
    CONSTRAINT nn_nom CHECK (nom IS NOT NULL),
    CONSTRAINT ck_nutriscore
        CHECK (nutriscore IN ('A', 'B', 'C', 'D', 'E')),
    CONSTRAINT ck_nova
        CHECK (nova BETWEEN 1 AND 4),
    CONSTRAINT ck_completude
        CHECK (completude BETWEEN 0 AND 100)
)
NESTED TABLE nutriments STORE AS nt_nutriments;