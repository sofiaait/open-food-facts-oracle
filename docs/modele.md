# Modèle objet-relationnel

Diagramme des types Oracle (les justifications des choix sont dans le README).

```mermaid
classDiagram
    direction TB

    class t_nutriment {
        +VARCHAR2 nom
        +NUMBER valeur
    }
    class t_nutriments {
        <<NESTED TABLE OF t_nutriment>>
    }
    class t_additifs {
        <<VARRAY(30) OF VARCHAR2>>
    }

    class t_produit {
        <<NOT FINAL>>
        +VARCHAR2 code
        +VARCHAR2 nom
        +VARCHAR2 marques
        +VARCHAR2 quantite
        +CHAR nutriscore
        +NUMBER nova
        +VARCHAR2 categorie_precise
        +NUMBER completude
        +t_nutriments nutriments
        +t_additifs additifs
        +nutr(p_nom VARCHAR2) NUMBER
        +alerte() VARCHAR2
        +cle() NUMBER  MAP
    }
    class t_boisson {
        +CHAR sucree
        +alerte() VARCHAR2  OVERRIDING
    }
    class t_laitier {
        +CHAR allege
        +alerte() VARCHAR2  OVERRIDING
    }
    class t_snack {
        +CHAR sale
        +alerte() VARCHAR2  OVERRIDING
    }

    class t_ingredient {
        +VARCHAR2 code
        +NUMBER ing_no
        +NUMBER parent_no
        +NUMBER rang
        +VARCHAR2 tag
        +VARCHAR2 texte
        +NUMBER pourcentage
        +REF t_produit produit
        +REF t_ingredient parent
    }

    t_produit <|-- t_boisson : UNDER
    t_produit <|-- t_laitier : UNDER
    t_produit <|-- t_snack : UNDER

    t_produit *-- t_nutriments : nutriments
    t_nutriments *-- t_nutriment : éléments
    t_produit *-- t_additifs : additifs

    t_ingredient --> t_produit : produit (REF, SCOPE produits)
    t_ingredient --> t_ingredient : parent (REF, SCOPE ingredients)
```

## Tables d'objets

| Table | Type | Contraintes | Stockage |
|---|---|---|---|
| `produits` | `t_produit` (et ses sous-types) | `PRIMARY KEY (code)`, `nom NOT NULL`, `CHECK` sur `nutriscore` (A à E) et `nova` (1 à 4) | `NESTED TABLE nutriments STORE AS produits_nutriments_nt` ; le VARRAY `additifs` est stocké dans la ligne |
| `ingredients` | `t_ingredient` | `PRIMARY KEY (code, ing_no)`, `SCOPE FOR (produit) IS produits`, `SCOPE FOR (parent) IS ingredients` | — |
