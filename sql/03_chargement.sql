BEGIN
  -- 1) VIANDE et AUTRE -> instances du type de base t_produit
  INSERT INTO produits
  SELECT t_produit(
           s.code, s.nom, s.marques, s.quantite, s.nutriscore, s.nova,
           s.categorie_precise, s.completude,
           CAST(MULTISET(SELECT t_nutriment(n.nutriment, n.valeur_100g)
                         FROM stg_nutriments n
                         WHERE n.code = s.code) AS t_nutriments),
           CAST(MULTISET(SELECT a.additif
                         FROM stg_additifs a
                         WHERE a.code = s.code) AS t_additifs))
  FROM stg_produits s
  WHERE s.famille IN ('VIANDE', 'AUTRE');
  DBMS_OUTPUT.PUT_LINE('t_produit (VIANDE + AUTRE) : ' || SQL%ROWCOUNT);

  -- 2) BOISSON -> t_boisson ; sucree = 'O' si sugars > 5 g / 100 g
  INSERT INTO produits
  SELECT t_boisson(
           s.code, s.nom, s.marques, s.quantite, s.nutriscore, s.nova,
           s.categorie_precise, s.completude,
           CAST(MULTISET(SELECT t_nutriment(n.nutriment, n.valeur_100g)
                         FROM stg_nutriments n
                         WHERE n.code = s.code) AS t_nutriments),
           CAST(MULTISET(SELECT a.additif
                         FROM stg_additifs a
                         WHERE a.code = s.code) AS t_additifs),
           CASE WHEN (SELECT n.valeur_100g FROM stg_nutriments n
                      WHERE n.code = s.code AND n.nutriment = 'sugars') > 5
                THEN 'O' ELSE 'N' END)
  FROM stg_produits s
  WHERE s.famille = 'BOISSON';
  DBMS_OUTPUT.PUT_LINE('t_boisson : ' || SQL%ROWCOUNT);

  -- 3) LAITIER -> t_laitier ; allege = 'O' si fat < 3 g / 100 g
  INSERT INTO produits
  SELECT t_laitier(
           s.code, s.nom, s.marques, s.quantite, s.nutriscore, s.nova,
           s.categorie_precise, s.completude,
           CAST(MULTISET(SELECT t_nutriment(n.nutriment, n.valeur_100g)
                         FROM stg_nutriments n
                         WHERE n.code = s.code) AS t_nutriments),
           CAST(MULTISET(SELECT a.additif
                         FROM stg_additifs a
                         WHERE a.code = s.code) AS t_additifs),
           CASE WHEN (SELECT n.valeur_100g FROM stg_nutriments n
                      WHERE n.code = s.code AND n.nutriment = 'fat') < 3
                THEN 'O' ELSE 'N' END)
  FROM stg_produits s
  WHERE s.famille = 'LAITIER';
  DBMS_OUTPUT.PUT_LINE('t_laitier : ' || SQL%ROWCOUNT);

  -- 4) SNACK -> t_snack ; sale = 'O' si salt > 1,5 g / 100 g
  INSERT INTO produits
  SELECT t_snack(
           s.code, s.nom, s.marques, s.quantite, s.nutriscore, s.nova,
           s.categorie_precise, s.completude,
           CAST(MULTISET(SELECT t_nutriment(n.nutriment, n.valeur_100g)
                         FROM stg_nutriments n
                         WHERE n.code = s.code) AS t_nutriments),
           CAST(MULTISET(SELECT a.additif
                         FROM stg_additifs a
                         WHERE a.code = s.code) AS t_additifs),
           CASE WHEN (SELECT n.valeur_100g FROM stg_nutriments n
                      WHERE n.code = s.code AND n.nutriment = 'salt') > 1.5
                THEN 'O' ELSE 'N' END)
  FROM stg_produits s
  WHERE s.famille = 'SNACK';
  DBMS_OUTPUT.PUT_LINE('t_snack : ' || SQL%ROWCOUNT);

  COMMIT;
END;
/

COMMIT;
