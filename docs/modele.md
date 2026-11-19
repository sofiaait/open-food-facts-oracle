
# Diagramme de classes — Nutri Détective

```mermaid
classDiagram
    class t_nutriment {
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
        +nutr(p_nom VARCHAR2) NUMBER
        +alerte() VARCHAR2
        +cle() NUMBER
    }

    class t_boisson {
        +CHAR sucree
        +alerte() VARCHAR2
    }

    class t_laitier {
        +CHAR allege
    }

    class t_snack {
        +CHAR sale
        +alerte() VARCHAR2
    }

    t_produit <|-- t_boisson
    t_produit <|-- t_laitier
    t_produit <|-- t_snack

    t_produit "1" *-- "0..1" t_nutriments : nutriments
    t_produit "1" *-- "0..1" t_additifs : additifs
    t_nutriments "1" *-- "0..*" t_nutriment : contient
```

