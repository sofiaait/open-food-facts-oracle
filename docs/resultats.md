# Résultats — parties B, C et D

---

## Partie B — Chargement et contrôles

### B.1 Nombre de lignes des tables `stg_*`
- Fichier : `sql/04_controles.sql`
- Nombre de lignes obtenues : 7

stg_produits,20000
stg_nutriments,152403
stg_ingredients,273061
stg_additifs,38881
stg_allergenes,28160
stg_labels,52306
stg_categories,153232

Commentaire : les sept comptages sont identiques à ceux du tableau de `donnees/SOURCE.md` (20 000 produits, 152 403 nutriments, 273 061 ingrédients, 38 881 additifs, 28 160 allergènes, 52 306 labels, 153 232 catégories) : l'import des CSV est complet.

### B.3 Contrôle 1 — Nombre total de produits
- Fichier : `sql/04_controles.sql`

20000,20000

Commentaire : la table d'objets `produits` contient autant de produits que `stg_produits` (20 000) ; aucun produit n'a été perdu au chargement.

### B.3 Contrôle 2 — Nombre de produits par type
- Fichier : `sql/04_controles.sql`
- Notions : `VALUE(p) IS OF (ONLY t_produit)`, `IS OF (sous-type)`, `TREAT`

1. t_produit (instances propres),11508
2. t_boisson,1738
3. t_laitier,1970
4. t_snack,4784

Commentaire : le type est lu sur les objets eux-mêmes. Les instances propres de `t_produit` (11 508) correspondent bien aux familles VIANDE (1 453) + AUTRE (10 055) ; les sous-types correspondent aux familles BOISSON (1 738), LAITIER (1 970) et SNACK (4 784). Attributs propres : 1 089 boissons sucrées, 408 laitiers allégés, 393 snacks salés.

### B.3 Contrôle 3 — Produits sans nutriment `fiber`
- Fichier : `sql/04_controles.sql`
- Notions : `TABLE(p.nutriments)`

7555

Commentaire : 7 555 produits (37,8 %) n'ont aucune ligne `fiber`, aussi bien dans le modèle objet que dans `stg_nutriments`. Il s'agit d'une valeur non renseignée, pas d'une teneur nulle : la méthode `nutr('fiber')` renvoie alors `NULL`.

### B.3 Contrôle 4 — Éléments des collections
- Fichier : `sql/04_controles.sql`

nutriments (NESTED TABLE),152403,152403
additifs (VARRAY),38881,38881

Commentaire : la nested table `nutriments` contient 152 403 éléments et le VARRAY `additifs` 38 881, exactement le nombre de lignes de `stg_nutriments` et de `stg_additifs`. Le maximum observé est de 24 additifs pour un produit, ce qui confirme qu'un `VARRAY(30)` suffit.

---