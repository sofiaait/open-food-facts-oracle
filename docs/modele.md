
# Diagramme de classes — Nutri Détective

```mermaid
classDiagram
    direction TB

    class t_nutriment {
        <<OBJECT>>
        +VARCHAR2 nom
        +NUMBER valeur
    }

    class t_nutriments {
        <<NESTED_TABLE>>
    }

    class t_additifs {
        <<VARRAY_30>>
    }

    class t_produit {
        <<OBJECT_NOT_FINAL>>
        +VARCHAR2 code
        +VARCHAR2 nom
        +VARCHAR2 marques
        +VARCHAR2 quantite
        +VARCHAR2 nutriscore
        +NUMBER nova
        +VARCHAR2 categorie_precise
        +NUMBER completude
        +t_nutriments nutriments
        +t_additifs additifs
        +nutr(p_nom) NUMBER
        +alerte() VARCHAR2
        +cle() NUMBER
    }

    class t_boisson {
        <<OBJECT>>
        +CHAR sucree
        +alerte() VARCHAR2
    }

    class t_laitier {
        <<OBJECT>>
        +CHAR allege
    }

    class t_snack {
        <<OBJECT>>
        +CHAR sale
        +alerte() VARCHAR2
    }

    class produit {
        <<OBJECT_TABLE>>
        +code PK
        +nom NOT_NULL
        +nutriscore A_B_C_D_E
        +nova 1_a_4
        +completude 0_a_100
    }

    t_produit <|-- t_boisson
    t_produit <|-- t_laitier
    t_produit <|-- t_snack

    t_produit *-- t_nutriments : nutriments
    t_produit *-- t_additifs : additifs
    t_nutriments "1" *-- "0..*" t_nutriment : contient

    produit --> t_produit : OF

    note for t_produit "cle est MAP sur energy-kcal"
    note for t_boisson "alerte OVERRIDING si sugars > 10"
    note for t_snack "alerte OVERRIDING si salt > 1.5"
    note for t_additifs "Maximum 30 VARCHAR2(200 CHAR)"
    note for produit "Nutriments stockes dans nt_nutriments"
```
