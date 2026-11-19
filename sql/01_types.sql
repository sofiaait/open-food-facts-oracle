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
  additifs          t_additifs,
  MEMBER FUNCTION nutr(p_nom VARCHAR2) RETURN NUMBER,
  MEMBER FUNCTION alerte RETURN VARCHAR2,
  MAP MEMBER FUNCTION cle RETURN NUMBER
) NOT FINAL;
/

CREATE TYPE t_boisson UNDER t_produit (sucree CHAR(1),
  OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2);
/

CREATE TYPE t_laitier UNDER t_produit (allege CHAR(1),
  OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2);
/

CREATE TYPE t_snack UNDER t_produit (sale CHAR(1),
  OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2);
/