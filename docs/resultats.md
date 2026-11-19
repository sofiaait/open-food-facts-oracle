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

## Partie D — Ingrédients et arbre de références

### D.2 Contrôles du chargement
- Fichier : `sql/06_ingredients.sql`

273061,273061,190591,190591

Commentaire : 273 061 ingrédients dans la table d'objets comme dans `stg_ingredients`, dont 190 591 sans parent (premier niveau) dans les deux cas ; aucune référence parent introuvable.

### D1. Profondeur maximale d'un arbre d'ingrédients
- Fichier : `sql/06_ingredients.sql`
- Notions : requête hiérarchique sur les références (`PRIOR REF(i) = i.parent`)
- Nombre de lignes obtenues : 1, puis 92 produits

profondeur : 4 et les produits : 

00000015,Madeleines ChocoLait
00242905,Minestrone Soup with Bacon
0040000446514,M &M'S Pretzel Sharing Size
00680813,Maxi Burger charolais
0205122012799,Tartelette citron meringué
0209752025914,Moelleux au chocolat
0210521007543,Boule de campagne
0220235017059,tartelettes fraises
2000000315249,Muffin Dble Choco.x2 Décongelé
20233792,Tomate olive ... 

Commentaire : la profondeur maximale est 4 ; elle est atteinte par 92 produits. La condition `PRIOR i.code = i.code` permet à Oracle d'utiliser l'index de la clé primaire : la requête s'exécute en quelques secondes.

### D2. Produits dont le sucre est le premier ingrédient
- Fichier : `sql/06_ingredients.sql`

1114

A,2
B,2
C,14
D,107
E,989

Commentaire : 1 114 produits ont le sucre comme premier ingrédient ; 989 sont classés E et 107 D, seulement 2 en A et 2 en B. Le Nutri-Score est donc cohérent avec la place du sucre dans la liste des ingrédients.

### D3. Arbre indenté des ingrédients d'un produit (0055712100142, « Whole Grain Cereal »)
2

1,wheat,en:wheat,1,,Whole Grain Cereal
1,Sugars,en:sugar,2,,Whole Grain Cereal
1,Salt,en:salt,3,,Whole Grain Cereal
1,Vitamins,en:vitamins,4,,Whole Grain Cereal
1,minerals,en:minerals,5,,Whole Grain Cereal



### D4. Les 10 tags d'ingrédients présents dans le plus de produits
- Fichier : `sql/06_ingredients.sql`
- Nombre de lignes obtenues : 10

en:salt,10328
en:sugar,7913
en:water,7267
en:wheat-flour,4035
en:natural-flavouring,3102
en:e330,3023
en:flavouring,2990
en:sunflower-oil,2872
en:colza-oil,2204
en:onion,2019

Commentaire : le sel (`en:salt`) est présent dans plus de la moitié des produits, devant le sucre et l'eau. Le comptage porte sur les produits distincts (un tag présent à plusieurs niveaux d'un même produit compte une fois) ; ex æquo départagés par ordre alphabétique.
