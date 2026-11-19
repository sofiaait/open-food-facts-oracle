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