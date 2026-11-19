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
# Partie C — Interrogation du modèle objet Oracle
# Partie C — Interrogation du modèle objet Oracle

## C1 — Les 5 produits les plus sucrés de chaque sous-type

**Question :** Quels sont les cinq produits les plus sucrés parmi les boissons, les produits laitiers et les snacks ?

**Notions utilisées :** méthode objet `p.nutr('sugars')`, polymorphisme avec `IS OF (ONLY ...)`, fonction analytique `ROW_NUMBER()`.

**Résultats :**

| Type | Code | Produit | Sucres (g/100 g) |
|---|---|---|---:|
| BOISSON | 5022032114888 | Whittard Dreamtime Instant Tea 450G | 96 |
| BOISSON | 5022032133582 | Lychee & Mango | 95 |
| BOISSON | 8001840326376 | Estratto zuccherato di camomilla solubile classica | 95 |
| BOISSON | 3047960040117 | Apéritif Gambetta | 87 |
| BOISSON | 3274510004507 | Sirop de fruits rouges | 85 |
| LAITIER | 00318518 | French Mild Brie | 69,7 |
| LAITIER | 7613036954198 | NESTLE® Lait Concentré Sucré Sans Lactose | 61 |
| LAITIER | 7613036443388 | Lait Concentré Sucré 4%MG | 57,1 |
| LAITIER | 3168390008932 | Choccocino | 54,8 |
| LAITIER | 3596710363551 | Croustillant chocolat, noisettes, amandes | 39 |

**Nombre de lignes affichées :** 10.

**Observation :** Les boissons présentent des teneurs en sucres particulièrement élevées, allant de 85 à 96 g/100 g parmi les cinq premières. Les produits laitiers affichés présentent des valeurs comprises entre 39 et 69,7 g/100 g. Ces résultats permettent d'identifier les produits les plus sucrés dans chaque catégorie. Les résultats des snacks ne figurent pas dans l'extrait obtenu et restent à compléter pour répondre entièrement à la question.

---

## C2 — Additifs fréquents dans les produits NOVA 4

**Question :** Quels additifs sont présents dans strictement plus de 5 % des produits classés NOVA 4 ?

**Notions utilisées :** dépliage d'une collection avec `TABLE(p.additifs)`, agrégation `COUNT(DISTINCT ...)`, regroupement `GROUP BY` et filtrage `HAVING`.

**Résultats :**

| Additif | Nombre de produits | Pourcentage |
|---|---:|---:|
| en:e330 | 2 568 | 21,21 % |
| en:e322 | 2 478 | 20,46 % |
| en:e322i | 1 953 | 16,13 % |
| en:e500 | 1 554 | 12,83 % |
| en:e14xx | 1 535 | 12,68 % |
| en:e471 | 1 156 | 9,55 % |
| en:e415 | 1 115 | 9,21 % |
| en:e440 | 1 096 | 9,05 % |
| en:e300 | 998 | 8,24 % |
| en:e450 | 960 | 7,93 % |

**Nombre de lignes affichées :** 10.

**Observation :** L'additif `en:e330` est le plus fréquent avec 2 568 produits, soit 21,21 % des produits NOVA 4. Il est suivi de `en:e322` avec 20,46 % et de `en:e322i` avec 16,13 %. Ces résultats montrent que certains additifs sont présents dans une proportion importante des produits ultra-transformés. Ils permettent à l'association de repérer les additifs les plus courants dans cette catégorie.

---

## C3 — Produits Nutri-Score A plus sucrés que la moyenne des produits D

**Question :** Combien de produits classés Nutri-Score A contiennent plus de sucres que la moyenne des produits classés D ? Donner dix exemples.

**Notions utilisées :** méthode objet `p.nutr('sugars')`, sous-requête, agrégation `AVG()`, tri `ORDER BY`.

**Résultat du comptage :** 40 produits.

**Dix exemples :**

| Code | Produit | Sucres (g/100 g) |
|---|---|---:|
| 3299344160328 | La compote framboises épépinées | 20 |
| 3554983009842 | Coulis de fruits rouges | 20 |
| 3770043028008 | Pâte à tartiner Chocolat | 18,2 |
| 3560071074166 | Assaisonnement spécial recette à l'italienne | 18 |
| 5600317477417 | Ideamix | 17,8 |
| 20439552 | Birnenkompott mit Zimt | 17,4 |
| 3608580783718 | Dessert Pomme Abricot | 17 |
| 3608580805953 | Pomme Myrtille | 17 |
| 3760278561562 | Compote Pomme Banane | 17 |
| 3760324844298 | Muesli etudiant bio en sachet kraft | 17 |

**Nombre de lignes affichées :** 10 exemples, sur 40 produits répondant au critère.

**Observation :** La requête a identifié 40 produits classés Nutri-Score A dont la teneur en sucres dépasse la moyenne des produits classés D. Parmi les exemples, la compote de framboises et le coulis de fruits rouges contiennent chacun 20 g de sucres pour 100 g. Cela montre qu'un Nutri-Score favorable ne garantit pas une faible teneur en sucres, puisque ce classement repose sur plusieurs critères nutritionnels.

---

## C4 — Les 10 marques ayant le plus de produits sans additif renseigné

**Question :** Quelles sont les dix marques possédant le plus grand nombre de produits sans additif renseigné ?

**Notions utilisées :** dépliage d'une collection avec `TABLE()`, sous-requête `NOT EXISTS`, fonctions `TRIM()`, `SUBSTR()`, `INSTR()`, agrégation `COUNT()` et regroupement `GROUP BY`.

**Résultats :**

| Marque | Nombre de produits |
|---|---:|
| U | 268 |
| Carrefour | 248 |
| Auchan | 224 |
| Casino | 130 |
| Marque Repère | 87 |
| Picard | 84 |
| Leader Price | 74 |
| Monoprix | 71 |
| La Vie Claire | 67 |
| Cora | 54 |

**Nombre de lignes retournées :** 10.

**Observation :** La marque U arrive en première position avec 268 produits sans additif renseigné, suivie de Carrefour avec 248 produits et d'Auchan avec 224 produits. Plusieurs marques de distributeurs apparaissent parmi les premières positions. Toutefois, l'absence d'additif renseigné dans la base ne signifie pas nécessairement que ces produits ne contiennent aucun additif.

---

## C5 — Médiane de la teneur en sel selon le sous-type

**Question :** Quelle est la teneur médiane en sel pour les boissons, les produits laitiers, les snacks et les autres produits ?

**Notions utilisées :** méthode objet `p.nutr('salt')`, polymorphisme avec `IS OF (ONLY ...)`, fonction d'agrégation `MEDIAN()` et regroupement `GROUP BY`.

**Résultats :**

| Catégorie | Médiane du sel (g/100 g) |
|---|---:|
| AUTRES | 0,781 |
| BOISSON | 0,01 |
| LAITIER | 0,2 |
| SNACK | 0,4 |

**Nombre de lignes retournées :** 4.

**Observation :** Les produits de la catégorie AUTRES présentent la médiane de sel la plus élevée, avec environ 0,781 g/100 g. Ils sont suivis des snacks avec 0,4 g/100 g, puis des produits laitiers avec 0,2 g/100 g. Les boissons possèdent la médiane la plus faible, avec 0,01 g/100 g. Cette comparaison met en évidence des différences de teneur en sel entre les catégories.

---

## C6 — Alertes nutritionnelles selon le sous-type

**Question :** Quelles alertes nutritionnelles sont générées pour les différents sous-types de produits ?

**Notions utilisées :** appel de la méthode objet `p.alerte()`, liaison dynamique grâce à la redéfinition de la méthode dans les sous-types, polymorphisme avec `IS OF (ONLY ...)`.

**Résultats :**

| Type | Code | Produit | Nutri-Score | Alerte |
|---|---|---|---|---|
| BOISSON | 0011110851956 | White grape 100% juice, white grape | E | Boisson très sucrée |
| BOISSON | 00117449 | Freshly Squeezed Still Lemonade | E | — |
| BOISSON | 0012000012785 | Diet Green Tea Citrus | C | — |
| BOISSON | 0012000140945 | Mtn Dew | E | Boisson très sucrée |
| BOISSON | 0012000804083 | 7up mini | E | — |
| BOISSON | 0012345678905 | Sphère plaisir | B | — |
| BOISSON | 0014800515336 | Clamato El Original | E | — |
| BOISSON | 0014800582260 | 100% juice from concentrate | B | — |
| BOISSON | 0016229001711 | Coconut Milk | E | — |
| BOISSON | 0016229001919 | Lait de coco | E | — |

**Nombre de lignes affichées :** 10.

**Observation :** Parmi les dix boissons affichées, deux déclenchent l'alerte « Boisson très sucrée » : White grape 100% juice et Mtn Dew. Les autres ne présentent pas d'alerte renseignée. On remarque également que plusieurs boissons classées Nutri-Score E ne déclenchent pas cette alerte, ce qui montre que la méthode applique des critères spécifiques plutôt que de se baser uniquement sur le Nutri-Score. L'extrait ne contient que des boissons ; il reste à comparer les résultats des autres sous-types pour illustrer complètement la liaison dynamique.

---

## C7 — Produits ayant le plus de nutriments renseignés

**Question :** Quels sont les dix produits possédant le plus grand nombre de valeurs nutritionnelles renseignées ?

**Notions utilisées :** dépliage de la collection `nutriments` avec `TABLE(p.nutriments)`, agrégations `COUNT()` et `SUM()` sur les éléments de la collection, regroupement `GROUP BY` et tri `ORDER BY`.

**Résultats :**

| Code | Produit | Nombre de nutriments | Somme des valeurs |
|---|---|---:|---:|
| 00000015 | Madeleines ChocoLait | 8 | 583,28 |
| 0000112302546 | velouté de 10 légumes | 8 | 42,21 |
| 0001001776669 | Sirop de dattes | 8 | 443,1 |
| 00014526 | Betteraves rouges | 8 | 67,9 |
| 00014922 | Ciabatta Rôti de porc moutarde | 8 | 275,2 |
| 00015011 | Ciabatta Vietnamien | 8 | 196,5 |
| 00015509 | Baguette Niçois | 8 | 242,1 |
| 0002000007201 | Seeded hamburger 8 enriched buns | 8 | 324,63 |
| 00025638 | Émincé de ble sauce Madras | 8 | 207,39 |
| 00031103 | Cheesecake | 8 | 429,3 |

**Nombre de lignes retournées :** 10.

**Observation :** Les dix produits affichés possèdent chacun huit nutriments renseignés. Le nombre de nutriments constitue un indicateur de la quantité d'informations nutritionnelles disponibles pour un produit. Les sommes des valeurs sont différentes d'un produit à l'autre, mais elles ne peuvent pas être interprétées comme un score nutritionnel, car les nutriments peuvent être exprimés dans des unités différentes.

---

## C8 — Classement des produits avec la méthode MAP

**Question :** Quels sont les premiers produits selon l'ordre défini par la méthode MAP du type objet ?

**Notions utilisées :** tri d'objets avec `ORDER BY VALUE(p)` et utilisation de la méthode `MAP` définie dans `t_produit`.

**Résultats :**

| Code | Produit | Nutri-Score |
|---|---|---|
| 0084909005229 | Farine de Riz Gluant au Pandan | B |
| 0055577107881 | Crisp minis - galettes de riz et de maïs | C |
| 0054100004000 | Kosher dill baby wholes pickles imp | D |
| 0041498205072 | Coconut oil unrefined, cold-pressed virgin oil | E |
| 00383080 | Fine Egg Noodles | B |
| 0033383652016 | Spinach | A |
| 0011194558550 | Stuffed manzanilla olives | A |
| 03277924 | Huile d'Olive Vierge Extra Classico | B |
| 0292477060544 | 2 Faux-Filets de Bœuf | A |
| 0292451078589 | 2 tournedos dans le filet | A |

**Nombre de lignes affichées :** 10.

**Observation :** Le classement est obtenu directement à partir des objets de la table `PRODUITS` grâce à `ORDER BY VALUE(p)`. Oracle utilise la méthode `MAP` définie dans le type objet pour comparer les produits et déterminer leur ordre. Les produits affichés possèdent des Nutri-Scores différents, allant de A à E. Le classement ne correspond donc pas à un simple tri alphabétique ou à un tri direct sur le Nutri-Score.

---

## Récapitulatif des notions Oracle utilisées

| Notion obligatoire | Requête(s) |
|---|---|
| Appel d'une méthode objet `p.methode(...)` | C1, C3, C5, C6 |
| Liaison dynamique avec `alerte()` | C6 |
| Dépliage d'une collection avec `TABLE(...)` | C2, C4, C7 |
| Polymorphisme avec `IS OF (ONLY ...)` | C1, C5, C6 |
| Polymorphisme avec `TREAT(... AS sous_type)` | À compléter dans C8 |
| Tri d'objets avec `ORDER BY VALUE(p)` et MAP | C8 |
| Agrégation sur les éléments d'une collection | C2, C7 |

## Conclusion

Les requêtes de la partie C ont permis d'analyser les produits alimentaires à partir du modèle objet-relationnel Oracle. Elles ont notamment permis d'identifier les produits les plus sucrés, les additifs fréquents dans les produits NOVA 4, les marques ayant le plus de produits sans additif renseigné et les différences de teneur en sel entre les catégories.
Cette partie a également permis de mettre en pratique plusieurs fonctionnalités objet-relationnelles d'Oracle, notamment les méthodes d'objets, les collections, le polymorphisme, la liaison dynamique et le tri d'objets à l'aide d'une méthode MAP.

## Partie D — Ingrédients et arbre de références

### D.2 — Contrôles du chargement

- **Fichier :** `sql/06_ingredients.sql`
- **Nombre de lignes obtenues :** 1

| Contrôle | Table objet | Table de staging |
|---|---:|---:|
| Nombre total d'ingrédients | 273 061 | 273 061 |
| Ingrédients sans parent | 190 591 | 190 591 |

**Commentaire :** La table d'objets contient 273 061 ingrédients, soit exactement le même nombre que `stg_ingredients`. Parmi eux, 190 591 ingrédients n'ont pas de parent et se trouvent donc au premier niveau. Aucune référence parent introuvable n'a été détectée.

---

### D1 — Profondeur maximale d'un arbre d'ingrédients

- **Fichier :** `sql/06_ingredients.sql`
- **Notions utilisées :** requête hiérarchique sur les références avec `PRIOR REF(i) = i.parent`.
- **Nombre de lignes obtenues :** 1 pour la profondeur maximale, puis 92 produits.

**Résultat :**

| Indicateur | Valeur |
|---|---:|
| Profondeur maximale | 4 |
| Nombre de produits atteignant cette profondeur | 92 |

**Exemples de produits :**

| Code | Nom du produit |
|---|---|
| 00000015 | Madeleines ChocoLait |
| 00242905 | Minestrone Soup with Bacon |
| 0040000446514 | M &M'S Pretzel Sharing Size |
| 00680813 | Maxi Burger charolais |
| 0205122012799 | Tartelette citron meringué |
| 0209752025914 | Moelleux au chocolat |
| 0210521007543 | Boule de campagne |
| 0220235017059 | tartelettes fraises |
| 2000000315249 | Muffin Dble Choco.x2 Décongelé |
| 20233792 | Tomate olive |

**Commentaire :** La profondeur maximale des arbres d'ingrédients est de 4. Cette profondeur est atteinte par 92 produits. La condition `PRIOR i.code = i.code` permet à Oracle d'utiliser l'index de la clé primaire, ce qui rend l'exécution de la requête rapide.

---

### D2 — Produits dont le sucre est le premier ingrédient

- **Fichier :** `sql/06_ingredients.sql`
- **Nombre total de produits :** 1 114

**Répartition par Nutri-Score :**

| Nutri-Score | Nombre de produits |
|---|---:|
| A | 2 |
| B | 2 |
| C | 14 |
| D | 107 |
| E | 989 |
| **Total** | **1 114** |

**Commentaire :** Parmi les 1 114 produits dont le sucre est le premier ingrédient, 989 sont classés Nutri-Score E et 107 sont classés D. Seulement deux produits sont classés A et deux autres B. Ces résultats montrent que la majorité des produits ayant le sucre comme premier ingrédient présentent un Nutri-Score défavorable.

---

### D3 — Arbre indenté des ingrédients d'un produit

- **Fichier :** `sql/06_ingredients.sql`
- **Produit étudié :** `0055712100142` — Whole Grain Cereal
- **Nombre de niveaux obtenus :** 2

**Résultats :**

| Niveau | Ingrédient | Tag | Position | Produit |
|---|---|---|---:|---|
| 1 | wheat | en:wheat | 1 | Whole Grain Cereal |
| 1 | Sugars | en:sugar | 2 | Whole Grain Cereal |
| 1 | Salt | en:salt | 3 | Whole Grain Cereal |
| 1 | Vitamins | en:vitamins | 4 | Whole Grain Cereal |
| 1 | minerals | en:minerals | 5 | Whole Grain Cereal |

**Commentaire :** L'arbre permet de représenter les ingrédients d'un produit selon leur organisation hiérarchique. Pour le produit Whole Grain Cereal, les cinq ingrédients affichés sont le blé, le sucre, le sel, les vitamines et les minéraux. Ils apparaissent tous au niveau 1 dans l'extrait présenté.

---

### D4 — Les 10 tags d'ingrédients présents dans le plus de produits

- **Fichier :** `sql/06_ingredients.sql`
- **Nombre de lignes obtenues :** 10

**Résultats :**

| Tag d'ingrédient | Nombre de produits |
|---|---:|
| en:salt | 10 328 |
| en:sugar | 7 913 |
| en:water | 7 267 |
| en:wheat-flour | 4 035 |
| en:natural-flavouring | 3 102 |
| en:e330 | 3 023 |
| en:flavouring | 2 990 |
| en:sunflower-oil | 2 872 |
| en:colza-oil | 2 204 |
| en:onion | 2 019 |

**Commentaire :** Le sel (`en:salt`) est l'ingrédient le plus fréquent, présent dans 10 328 produits, soit plus de la moitié des 20 000 produits étudiés. Il est suivi du sucre avec 7 913 produits et de l'eau avec 7 267 produits. Le comptage repose sur les produits distincts : lorsqu'un ingrédient apparaît plusieurs fois dans un même produit, celui-ci n'est comptabilisé qu'une seule fois. En cas d'égalité, les tags sont classés par ordre alphabétique.

---

### Conclusion de la partie D

Cette partie a permis de représenter les ingrédients sous forme d'objets Oracle reliés par des références `REF`. Les contrôles ont confirmé que les 273 061 ingrédients ont été chargés et que les références parent sont cohérentes.

Les requêtes hiérarchiques ont permis d'étudier la profondeur des arbres d'ingrédients et de retrouver les ingrédients d'un produit. Les analyses ont également mis en évidence la présence fréquente du sel et du sucre dans les produits alimentaires.