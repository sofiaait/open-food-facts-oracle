
BEGIN
  EXECUTE IMMEDIATE '
    CREATE TABLE produits OF t_produit (
      code       PRIMARY KEY,
      nom        NOT NULL,
      nutriscore CHECK (nutriscore IN (''A'',''B'',''C'',''D'',''E'')),
      nova       CHECK (nova BETWEEN 1 AND 4)
    )
    NESTED TABLE nutriments STORE AS produits_nutriments_nt';
END;
/
