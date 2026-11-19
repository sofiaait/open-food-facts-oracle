-- 00_staging.sql : tables relationnelles "plates" qui reçoivent les CSV fournis.
-- À exécuter UNE fois dans le schéma du groupe, puis importer chaque CSV
-- (DataGrip : clic droit sur la table > Import Data from File ; UTF-8, 1re ligne = en-têtes).
-- Ne modifiez ni la structure ni le contenu de ces tables : votre modèle objet
-- se construit À PARTIR d'elles (INSERT ... SELECT).
--
-- Les longueurs de texte sont en caractères (CHAR) et non en octets : les CSV
-- sont en UTF-8 et contiennent des caractères accentués.

BEGIN
  FOR t IN (SELECT table_name FROM user_tables WHERE table_name LIKE 'STG\_%' ESCAPE '\') LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
  END LOOP;
END;
/

CREATE TABLE stg_produits (
  code              VARCHAR2(30)       PRIMARY KEY,
  nom               VARCHAR2(300 CHAR) NOT NULL,
  marques           VARCHAR2(300 CHAR),
  quantite          VARCHAR2(100 CHAR),
  nutriscore        CHAR(1)            CHECK (nutriscore IN ('A','B','C','D','E')),
  nova              NUMBER(1)          CHECK (nova BETWEEN 1 AND 4),
  famille           VARCHAR2(10)       CHECK (famille IN ('BOISSON','LAITIER','SNACK','VIANDE','AUTRE')),
  categorie_precise VARCHAR2(200 CHAR),
  completude        NUMBER
);

CREATE TABLE stg_nutriments (
  code        VARCHAR2(30) REFERENCES stg_produits(code),
  nutriment   VARCHAR2(30),
  valeur_100g NUMBER,
  PRIMARY KEY (code, nutriment)
);

CREATE TABLE stg_ingredients (
  code               VARCHAR2(30) REFERENCES stg_produits(code),
  ingredient_no      NUMBER,             -- numéro du nœud, unique au sein d'un produit
  parent_no          NUMBER,             -- NULL = ingrédient de premier niveau
  rang               NUMBER,             -- position parmi les frères (1 = premier)
  tag                VARCHAR2(200 CHAR),
  texte              VARCHAR2(400 CHAR),
  pourcentage_estime NUMBER,
  PRIMARY KEY (code, ingredient_no)
);

CREATE TABLE stg_additifs   (code VARCHAR2(30) REFERENCES stg_produits(code), additif   VARCHAR2(200 CHAR));
CREATE TABLE stg_allergenes (code VARCHAR2(30) REFERENCES stg_produits(code), allergene VARCHAR2(200 CHAR));
CREATE TABLE stg_labels     (code VARCHAR2(30) REFERENCES stg_produits(code), label     VARCHAR2(200 CHAR));
CREATE TABLE stg_categories (code VARCHAR2(30) REFERENCES stg_produits(code), categorie VARCHAR2(200 CHAR));
