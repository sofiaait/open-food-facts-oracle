
-- ==========================================
-- 1. PRODUITS GENERIQUES : AUTRE ET VIANDE
-- ==========================================

INSERT INTO produit
SELECT t_produit(
    p.code,
    p.nom,
    p.marques,
    p.quantite,
    p.nutriscore,
    p.nova,
    p.categorie_precise,
    p.completude,

    CAST(
        MULTISET(
            SELECT t_nutriment(n.nutriment, n.valeur_100g)
            FROM stg_nutriments n
            WHERE n.code = p.code
        ) AS t_nutriments
    ),

    CAST(
        MULTISET(
            SELECT a.additif
            FROM stg_additifs a
            WHERE a.code = p.code
        ) AS t_additifs
    )
)
FROM stg_produits p
WHERE p.famille IN ('AUTRE', 'VIANDE');


-- ==========================================
-- 2. BOISSONS
-- ==========================================

INSERT INTO produit
SELECT t_boisson(
    p.code,
    p.nom,
    p.marques,
    p.quantite,
    p.nutriscore,
    p.nova,
    p.categorie_precise,
    p.completude,

    CAST(
        MULTISET(
            SELECT t_nutriment(n.nutriment, n.valeur_100g)
            FROM stg_nutriments n
            WHERE n.code = p.code
        ) AS t_nutriments
    ),

    CAST(
        MULTISET(
            SELECT a.additif
            FROM stg_additifs a
            WHERE a.code = p.code
        ) AS t_additifs
    ),

    CASE
        WHEN (
            SELECT MAX(n.valeur_100g)
            FROM stg_nutriments n
            WHERE n.code = p.code
              AND LOWER(n.nutriment) = 'sugars'
        ) > 10 THEN 'O'
        ELSE 'N'
    END
)
FROM stg_produits p
WHERE p.famille = 'BOISSON';


-- ==========================================
-- 3. PRODUITS LAITIERS
-- ==========================================

INSERT INTO produit
SELECT t_laitier(
    p.code,
    p.nom,
    p.marques,
    p.quantite,
    p.nutriscore,
    p.nova,
    p.categorie_precise,
    p.completude,

    CAST(
        MULTISET(
            SELECT t_nutriment(n.nutriment, n.valeur_100g)
            FROM stg_nutriments n
            WHERE n.code = p.code
        ) AS t_nutriments
    ),

    CAST(
        MULTISET(
            SELECT a.additif
            FROM stg_additifs a
            WHERE a.code = p.code
        ) AS t_additifs
    ),

    NULL
)
FROM stg_produits p
WHERE p.famille = 'LAITIER';


-- ==========================================
-- 4. SNACKS
-- ==========================================

INSERT INTO produit
SELECT t_snack(
    p.code,
    p.nom,
    p.marques,
    p.quantite,
    p.nutriscore,
    p.nova,
    p.categorie_precise,
    p.completude,

    CAST(
        MULTISET(
            SELECT t_nutriment(n.nutriment, n.valeur_100g)
            FROM stg_nutriments n
            WHERE n.code = p.code
        ) AS t_nutriments
    ),

    CAST(
        MULTISET(
            SELECT a.additif
            FROM stg_additifs a
            WHERE a.code = p.code
        ) AS t_additifs
    ),

    CASE
        WHEN (
            SELECT MAX(n.valeur_100g)
            FROM stg_nutriments n
            WHERE n.code = p.code
              AND LOWER(n.nutriment) = 'salt'
        ) > 1.5 THEN 'O'
        ELSE 'N'
    END
)
FROM stg_produits p
WHERE p.famille = 'SNACK';




