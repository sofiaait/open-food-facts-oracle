# TP noté de BDA : Oracle objet-relationnel

Master 1 Informatique

- Date : Jeudi 19 novembre 2026
- Durée : 6 heures. Heure limite de rendu : 16h30
- Travail en groupe de 2 ou 3 étudiants (deux versions du sujet, voir la section 3)
- Rendu : dépôt GitLab de l'université (la Forge), documentation en Markdown
- Outils : Oracle du serveur de l'université, DataGrip ou VS Code
- Documents et outils autorisés : cours, documents sur Internet, I.A. de façon modérée et déclarée à chaque utilisation en expliquant pourquoi.

Lisez tout le sujet avant de commencer.

## 1. Contexte

Une association de consommateurs souhaite pouvoir répondre à des questions telles que : ce yaourt « léger » est-il vraiment meilleur que celui d'à côté ? Quels additifs retrouve-t-on dans la plupart des produits ultra-transformés ? Le Nutri-Score est-il cohérent avec la teneur en sucre ?

Les données proviennent d'un extrait d'Open Food Facts (https://world.openfoodfacts.org), base collaborative de produits alimentaires. Vous disposez d'environ 20 000 produits vendus en France, avec leurs nutriments, leurs ingrédients (qui peuvent être imbriqués), leurs additifs, allergènes, labels et catégories.

Ce sont des données réelles, donc imparfaites : valeurs manquantes, saisies incohérentes, quasi-doublons. Il ne vous est pas demandé de les corriger. Vous devez les modéliser et les interroger, et signaler ce que vous constatez lorsque c'est utile.

Vous allez construire un modèle objet-relationnel Oracle à partir de ces données, le peupler, puis l'interroger.

## 2. Données fournies

L'archive de départ de votre groupe (`groupeXX`, à télécharger sur Eureka) contient :

- le dossier `donnees/`, avec les fichiers CSV (UTF-8, séparateur `,`, première ligne d'en-têtes) et un fichier `SOURCE.md` (origine, licence, date de l'extrait, nombre de lignes attendu dans chaque table après import). Chaque groupe dispose de son propre extrait : vos résultats sont propres à votre groupe et ne peuvent pas être comparés à ceux d'un autre groupe ;
- le script `sql_fourni/00_staging.sql`, qui crée les tables relationnelles « plates » `stg_*` destinées à recevoir les CSV.

Vous ne devez modifier ni la structure ni le contenu des tables `stg_*`. Votre modèle objet est construit à partir de ces tables.

Chaque groupe dispose d'un schéma Oracle, dont les paramètres de connexion vous sont donnés en début de séance. Ce schéma est **partagé** par les membres du groupe : prévenez les autres avant de lancer `00_nettoyage.sql` ou de recréer un type, car vous supprimez aussi leurs objets.

Mise en place du dépôt sur la Forge, dans le premier quart d'heure :

1. Un membre du groupe crée sur la Forge un projet **privé** nommé `bda-tp-groupeXX` (XX : numéro de votre groupe).
2. Il ajoute les autres membres avec le rôle *Maintainer*, pour que chacun puisse pousser sur la branche principale et poser le tag `rendu`. Il ajoute aussi l'enseignant avec le rôle *Reporter*.
3. Il décompresse l'archive de départ dans le projet, puis fait un premier commit et le pousse. Les autres membres clonent ensuite le projet.
4. Déposez l'URL du projet sur Eureka.

Pour pousser, il faut une clé SSH enregistrée sur la Forge, ou un jeton d'accès si vous passez par HTTPS. Si vous n'en avez pas, créez-la avant de commencer à écrire du SQL.

| Fichier et table | Contenu | Clé |
|---|---|---|
| `produits.csv`, table `stg_produits` | `code` (code-barres), `nom`, `marques`, `quantite`, `nutriscore` (A à E), `nova` (1 à 4), `famille`, `categorie_precise`, `completude` | `code` |
| `nutriments.csv`, table `stg_nutriments` | `nutriment`, `valeur_100g` (voir plus bas) | `(code, nutriment)` |
| `ingredients.csv`, table `stg_ingredients` | arbre des ingrédients : `ingredient_no`, `parent_no`, `rang`, `tag`, `texte`, `pourcentage_estime` | `(code, ingredient_no)` |
| `additifs.csv`, `allergenes.csv`, `labels.csv`, `categories.csv`, tables `stg_additifs`, etc. | un tag par ligne (par exemple `en:e330`, `en:gluten`, `en:organic`) | aucune |

Précisions sur les données :

- Nutriments : les valeurs sont données pour 100 g et identifiées par les chaînes `energy-kcal`, `fat`, `saturated-fat`, `carbohydrates`, `sugars`, `fiber`, `proteins` et `salt`. Les cinq nutriments `energy-kcal`, `fat`, `sugars`, `proteins` et `salt` sont présents pour tous les produits. Les trois autres (`saturated-fat`, `carbohydrates`, `fiber`) peuvent manquer.
- Familles : la colonne `famille` vaut `BOISSON`, `LAITIER`, `SNACK`, `VIANDE` ou `AUTRE`. Elle a été calculée par une règle simple au moment de l'extraction.
- Ingrédients : chaque produit a au moins un ingrédient. `ingredient_no` numérote les nœuds à l'intérieur d'un produit. `parent_no` vaut `NULL` pour un ingrédient de premier niveau ; sinon, il donne l'`ingredient_no` de l'ingrédient qui le contient (dans le même produit). `rang` est la position parmi les ingrédients de même parent (1 pour le premier cité). `pourcentage_estime` peut être `NULL`.
- Tags : un produit a au plus 30 additifs, 30 allergènes et 30 labels, sans doublon. Les catégories ne sont pas limitées : certains produits en ont plus de 40. Un `VARRAY(30)` de catégories ferait donc échouer le chargement.
- Un produit qui n'a aucune ligne dans `stg_additifs` est un produit pour lequel aucun additif n'est renseigné. Ce n'est pas forcément la même chose qu'un produit sans additif ; vous le commenterez le cas échéant.

## 3. Les deux versions

Tous les groupes traitent les parties A, B, C et D. Les trinômes traitent en plus les parties E et F. La charge de travail par personne est comparable dans les deux versions.

| Version | Parties à traiter |
|---|---|
| Binôme | A, B, C, D |
| Trinôme | A, B, C, D, E, F |

Les exigences de rendu (section 6) s'appliquent à tous les groupes et sont notées.

Un trinôme qui ne rend pas les parties E et F est noté avec le barème des trinômes : les points correspondants sont perdus.

## 4. Parties communes (binômes et trinômes)

### Partie A : modèle objet

1. Collections. Votre modèle doit utiliser au moins une `NESTED TABLE` et au moins un `VARRAY`. Justifiez chacun de ces choix dans le README, en une ou deux phrases : pourquoi ce type de collection pour ces données ? Vous n'êtes pas tenus de représenter toutes les tables de tags : modélisez celles dont vos requêtes ont besoin.
2. Héritage.
   - Créez un type de base pour les produits, déclaré `NOT FINAL`. Ce type doit rester instanciable, car les produits des familles `VIANDE` et `AUTRE` seront des instances du type de base.
   - Créez exactement trois sous-types (`UNDER`), correspondant aux familles `BOISSON`, `LAITIER` et `SNACK`.
   - Chaque sous-type doit déclarer au moins un attribut qui lui est propre. Cet attribut est renseigné au chargement, selon une règle que vous définissez à partir des données et que vous documentez. Exemple : pour une boisson, un indicateur « sucrée » qui vaut `'O'` si `sugars` est supérieur à 5 g pour 100 g.
3. Méthodes.
   - Le type de base doit déclarer exactement une méthode de comparaison, `MAP` ou `ORDER`. Justifiez ce choix ainsi que le critère retenu.
   - Il doit déclarer une méthode qui renvoie la valeur d'un nutriment à partir de son nom, et `NULL` si ce nutriment est absent.
   - Il doit déclarer une méthode `alerte` qui renvoie un court message, éventuellement `NULL`. Cette méthode est redéfinie (`OVERRIDING`) dans au moins deux sous-types, avec un comportement qui dépend de la famille (le sucre pour une boisson, le sel pour un snack, etc.).

   **Attention, appel d'une méthode héritée dans un sous-type.** Dans le corps (`CREATE TYPE BODY`) d'un sous-type, appelez les méthodes héritées du type de base en les préfixant par `SELF` :

   ```sql
   IF SELF.nutriment('sugars') > 10 THEN ...   -- correct
   IF nutriment('sugars') > 10 THEN ...        -- refusé : PLS-00201
   ```

   (`nutriment` désigne ici votre méthode d'accès à un nutriment.) Sans `SELF`, le corps du type est créé malgré tout, mais « avec des erreurs de compilation », et DataGrip ne le signale pas clairement. L'erreur n'apparaît que plus tard, au premier appel de la méthode dans une requête : `ORA-04063 : type body "…" comporte des erreurs`. Pour voir la vraie erreur :

   ```sql
   SELECT name, type, line, text FROM user_errors;
   ```

   Prenez l'habitude de lancer cette requête après chaque création de type ou de corps de type : elle doit renvoyer zéro ligne.
4. Stockage. Les produits doivent être stockés dans une seule table d'objets (`CREATE TABLE ... OF ...`), qui contient à la fois les instances du type de base et celles des trois sous-types. Déclarez les contraintes utiles, et au minimum la clé primaire.
5. Diagramme. Dans `docs/modele.md`, donnez un diagramme Mermaid (`classDiagram`) de vos types : attributs, méthodes, héritage, collections et, s'il y en a, références. GitLab affiche ce diagramme directement.

### Partie B : chargement et contrôles

1. Importez les CSV dans les tables `stg_*` (marche à suivre en section 9.1). Écrivez une requête qui affiche le nombre de lignes de chacune de ces tables, et vérifiez qu'il correspond au tableau de `donnees/SOURCE.md`.
2. Peuplez votre modèle objet uniquement avec des instructions `INSERT ... SELECT` à partir des tables `stg_*`, et si nécessaire des `UPDATE ... SET ... = (SELECT ...)` : constructeurs d'objets, `CAST(MULTISET(...) AS ...)`, etc. Les insertions ligne à ligne sont interdites. Vous pouvez écrire une instruction `INSERT` par type ou sous-type.
3. Écrivez un script de contrôle qui vérifie au minimum :
   - que le nombre total de produits dans votre table d'objets est égal à celui de `stg_produits` ;
   - le nombre de produits de chaque type (instances propres du type de base, avec `IS OF (ONLY ...)`, et chacun des sous-types), déterminé à partir du type des objets ;
   - le nombre de produits pour lesquels le nutriment `fiber` est absent (aucune ligne `fiber` pour ce produit) ;
   - pour chacune de vos collections, que le nombre total de ses éléments (tous produits confondus) est égal au nombre de lignes de la table `stg_*` dont elle est issue.

   Commentez ces résultats dans `docs/resultats.md`.

### Partie C : interrogation

Pour chaque requête, `docs/resultats.md` doit indiquer :
- la question, en français ;
- le nom du fichier SQL qui contient la requête ;
- le nombre de lignes obtenues et un extrait réel du résultat (10 lignes au plus) ;
- un commentaire d'une à trois phrases.

Interrogez votre modèle objet : c'est lui qui est évalué. Une table `stg_*` n'est utile que pour une donnée que vous n'avez pas modélisée ; signalez-le alors dans le commentaire. Pour chaque « top N » (C1, C4, D4, etc.), précisez comment vous traitez les ex æquo.

Questions obligatoires :

- C1. Pour chacun des trois sous-types, quels sont les 5 produits les plus sucrés (`sugars` pour 100 g) ? En cas d'ex æquo, précisez le choix que vous avez fait.
- C2. Quels additifs apparaissent dans plus de 5 % des produits ultra-transformés (`nova = 4`) ? Donnez le pourcentage de chacun, par ordre décroissant.
- C3. Combien de produits de Nutri-Score A ont une teneur en sucre strictement supérieure à la teneur moyenne en sucre des produits de Nutri-Score D ? Donnez-en 10.
- C4. Quelles sont les 10 marques qui ont le plus de produits sans additif renseigné ? La marque d'un produit est le texte qui précède la première virgule de `marques`, sans les espaces de début et de fin. Les produits sans marque sont exclus.
- C5. Quelle est la teneur médiane en sel de chacun des quatre groupes suivants : boissons, produits laitiers, snacks, autres produits (instances du type de base) ? Le groupe doit être déterminé à partir du type des objets, sans utiliser la colonne `famille` ni un attribut qui en serait la copie.

Questions libres :

- C6 à C8. Trois questions de votre choix, utiles à l'association.

Notions à couvrir. L'ensemble des requêtes C1 à C8 doit utiliser au moins une fois chacune des notions suivantes. Pour chaque requête, indiquez dans `docs/resultats.md` les notions qu'elle utilise.

- appel d'une méthode d'objet dans une requête (`p.methode(...)`) ;
- appel de la méthode `alerte` donnant des résultats différents selon le sous-type (liaison dynamique) ;
- dépliage d'une collection avec `TABLE(...)` ;
- polymorphisme : `TREAT(... AS sous_type)` pour lire un attribut propre à un sous-type, et `IS OF (ONLY ...)` ;
- tri d'objets (`ORDER BY VALUE(p)`) qui s'appuie sur votre méthode `MAP` ou `ORDER` ;
- une agrégation portant sur les éléments d'une collection.

### Partie D : ingrédients et arbre de références

Les ingrédients sont imbriqués : par exemple, « chocolat » contient « sucre », « beurre de cacao », etc.

1. Modèle. Créez un type et une table d'objets pour les ingrédients. Chaque ingrédient :
   - référence son produit par un `REF`, limité par `SCOPE` à votre table de produits ;
   - référence l'ingrédient qui le contient par un `REF`, limité par `SCOPE` à la table des ingrédients (`NULL` pour un ingrédient de premier niveau).

   Gardez aussi le code-barres et le numéro de nœud (`ingredient_no`), qui forment la clé primaire. Vous pouvez garder `parent_no` si cela vous aide au chargement.

   Complétez le diagramme de `docs/modele.md`.
2. Chargement. Peuplez cette table à partir de `stg_ingredients`, avec les mêmes règles qu'à la partie B (`INSERT ... SELECT`, puis `UPDATE` pour les références aux parents si besoin). Dans l'`UPDATE`, retrouvez l'ingrédient parent par son code-barres et son numéro de nœud (la clé primaire, donc indexée), jamais en comparant des références : comme pour `CONNECT BY` (voir plus bas), Oracle n'utilise pas d'index pour cette comparaison, et la mise à jour de 275 000 lignes risque de ne jamais se terminer. Vérifiez que le nombre d'ingrédients et le nombre d'ingrédients sans parent sont les mêmes que dans `stg_ingredients`.
3. Requêtes (même présentation qu'à la partie C) :
   - D1. Quelle est la profondeur maximale d'un arbre d'ingrédients (le premier niveau a la profondeur 1) ? Quels produits l'atteignent ?
   - D2. Combien de produits ont le sucre (tag `en:sugar`) comme premier ingrédient (premier niveau, `rang = 1`) ? Donnez la répartition de ce nombre par Nutri-Score.
   - D3. Pour un produit de votre choix qui a au moins trois niveaux d'ingrédients, affichez la liste de ses ingrédients, indentée selon la profondeur et dans l'ordre des rangs, à l'aide d'une requête hiérarchique (`START WITH ... CONNECT BY`, `ORDER SIBLINGS BY`).
   - D4. Quels sont les 10 tags d'ingrédients présents, à n'importe quel niveau, dans le plus grand nombre de produits distincts ?

   Au moins une de ces requêtes doit naviguer par les références (notation pointée sur un `REF`, `DEREF` ou `VALUE`) au lieu d'utiliser une jointure sur le code-barres.

   **Attention, performance des requêtes hiérarchiques (D1, D3).** Une requête comme celle-ci est correcte, mais elle peut tourner plus d'un quart d'heure sur vos données :

   ```sql
   SELECT MAX(LEVEL) FROM ingredients i
   START WITH i.parent IS NULL
   CONNECT BY PRIOR REF(i) = i.parent;
   ```

   Pourquoi : à chaque ingrédient atteint, `CONNECT BY` doit trouver ses fils, c'est-à-dire les lignes dont `parent` vaut la référence de cet ingrédient. Oracle ne sait pas utiliser d'index pour cette seule comparaison de références, même si vous indexez la colonne `parent`. Il relit donc les quelque 275 000 ingrédients pour chacun des ingrédients de premier niveau, soit plusieurs dizaines de milliards de comparaisons.

   Solution : ajoutez à la condition `CONNECT BY` que le fils appartient au même produit que son parent :

   ```sql
   CONNECT BY PRIOR i.code = i.code AND PRIOR REF(i) = i.parent
   ```

   (adaptez `i.code` au nom de votre attribut). Le résultat ne change pas, puisqu'un ingrédient et son parent sont toujours dans le même produit. Mais Oracle peut alors utiliser l'index de votre clé primaire, si elle commence par le code-barres : il ne cherche plus les fils que parmi la quinzaine d'ingrédients du produit. La requête prend alors environ une seconde. Le lien parent-enfant passe toujours par la `REF` : la requête reste valable pour la consigne de navigation par références.

   Si une requête tourne plus d'une minute, arrêtez-la (bouton *Stop* de DataGrip) plutôt que d'attendre : elle ne finira pas pendant la séance.

## 5. Parties supplémentaires (trinômes uniquement)

### Partie E : audit de la qualité des données par une méthode

L'objectif est que le modèle objet puisse détecter lui-même les incohérences des données.

1. Méthode `anomalies`.
   - Définissez un type collection de messages courts (par exemple `TABLE OF VARCHAR2(100 CHAR)`).
   - Ajoutez au type de base une méthode `anomalies` qui renvoie la collection des anomalies détectées pour un produit. Placez-la dans la définition du type (`01_types.sql`), pour que l'enchaînement des scripts reste rejouable.
   - Chaque anomalie est désignée par un code fixe, en majuscules (par exemple `SUCRES_SUP_GLUCIDES`).
   - Lorsque le produit ne présente aucune anomalie, la méthode renvoie une collection vide, et non `NULL`.
   - Une règle qui porte sur un nutriment absent ne s'applique pas : ce n'est pas une anomalie.
2. Règles. Implémentez au moins quatre règles, dont obligatoirement les deux suivantes :
   - `SUCRES_SUP_GLUCIDES` : `sugars` supérieur à `carbohydrates` ;
   - `AGS_SUP_LIPIDES` : `saturated-fat` supérieur à `fat` ;
   - au moins deux règles de votre choix. Par exemple : somme des macronutriments supérieure à 100 g ; énergie incohérente avec les macronutriments (environ 4 kcal/g pour les glucides et les protéines, 9 kcal/g pour les lipides, avec une tolérance que vous fixez et justifiez) ; teneur en sel supérieure à une valeur aberrante.
3. Requêtes (même présentation qu'à la partie C, résultats dans `docs/audit.md`) :
   - E1. Pour chaque code d'anomalie, le nombre et le pourcentage de produits concernés, en dépliant le résultat de la méthode avec `TABLE(p.anomalies())`.
   - E2. Pour chaque code d'anomalie, deux exemples de produits, avec les valeurs des nutriments qui justifient l'anomalie.
   - E3. Pour chaque Nutri-Score, le nombre total de produits et le nombre de produits qui ont au moins une anomalie.
   - E4. Les 10 produits qui cumulent le plus d'anomalies.
   - E5. Contre-vérification : pour `SUCRES_SUP_GLUCIDES`, une requête purement relationnelle sur les tables `stg_*` (sans appel de méthode) doit donner exactement le même nombre de produits qu'en E1. Affichez les deux nombres.
4. Propositions. Dans `docs/audit.md`, proposez pour chaque anomalie une règle de correction ou de rejet que vous appliqueriez dans un projet réel. Ne l'appliquez pas aux données.

### Partie F : logique métier et réflexion

1. Paquetage. Écrivez un paquetage PL/SQL `pkg_nutri` qui contient au minimum :
   - une fonction `score_maison(p_code)` qui renvoie votre propre score de qualité nutritionnelle. Documentez la formule dans le README, et comparez ce score au Nutri-Score officiel à l'aide d'une requête (par exemple, le score moyen pour chaque Nutri-Score) ;
   - une fonction `alternatives(p_code, p_n)` qui renvoie, sous forme de collection ou de `SYS_REFCURSOR`, au plus `p_n` produits du même type d'objet et de la même `categorie_precise`, dont le `score_maison` est strictement meilleur, classés du meilleur au moins bon.

   Montrez un appel de chacune de ces fonctions, avec son résultat.
2. Journalisation.
   - Créez une table `audit_modifs`.
   - Écrivez, sur votre table d'objets de produits, un trigger qui enregistre dans cette table toute modification du Nutri-Score : code, ancienne valeur, nouvelle valeur, utilisateur, date et heure.
   - Montrez son fonctionnement dans un bloc PL/SQL anonyme qui modifie le Nutri-Score d'un produit, affiche le contenu du journal avec `DBMS_OUTPUT` (à activer dans votre client) et se termine par `ROLLBACK`. Le `ROLLBACK` doit se trouver à l'intérieur du bloc : ainsi, la démonstration ne modifie rien, même si votre client est en mode auto-commit.
3. Analytique. Écrivez deux requêtes qui utilisent des fonctions de fenêtrage (`RANK`, `NTILE`, `AVG ... OVER (PARTITION BY ...)`, etc.) sur votre modèle objet, présentées comme à la partie C.
4. Réflexion (`docs/reflexion.md`, une page au maximum). Choisissez une des questions de la partie C. Comparez votre requête objet à une requête purement relationnelle équivalente sur les tables `stg_*`, après avoir vérifié que leurs résultats sont identiques. Comparez-les du point de vue :
   - de la lisibilité ;
   - du plan d'exécution (`EXPLAIN PLAN` et `DBMS_XPLAN.DISPLAY`, avec un extrait de chaque plan) ;
   - de la maintenabilité.

   Concluez : dans quels cas le modèle objet est-il pertinent, et dans quels cas ne l'est-il pas ?

## 6. Rendu sur la Forge

Seul le commit qui porte le tag `rendu` est évalué. Ce tag doit être poussé sur la Forge avant l'heure limite (`git tag rendu`, puis `git push origin rendu`). Un tag resté sur votre machine ne compte pas comme un rendu, et tout ce qui n'a pas été poussé est considéré comme absent. Pour déplacer le tag sur un commit plus récent avant l'heure limite : `git tag -f rendu`, puis `git push -f origin rendu`.

### Arborescence attendue

```
README.md
donnees/                   # fourni, ne pas modifier
sql_fourni/                # fourni, ne pas modifier
sql/
  00_nettoyage.sql         # supprime VOS objets (pas les tables stg_*)
  01_types.sql
  02_tables.sql
  03_chargement.sql
  04_controles.sql
  05_requetes.sql          # C1 à C8
  06_ingredients.sql       # partie D (modèle, chargement, contrôles, requêtes)
  07_audit.sql             # partie E (trinômes)
  08_metier.sql            # partie F (trinômes)
docs/
  modele.md                # diagramme Mermaid (les justifications vont dans le README)
  resultats.md             # parties B, C, D (et F.1 à F.3 pour les trinômes)
  audit.md                 # partie E (trinômes)
  reflexion.md             # partie F (trinômes)
```

Vous pouvez découper un fichier en plusieurs (`05a_...`, `05b_...`, ou `docs/resultats_C.md`, `docs/resultats_D.md`), à condition que l'ordre d'exécution et l'organisation restent clairs.

### README

Le README doit contenir :

1. les noms des membres du groupe ;
2. la répartition du travail, c'est-à-dire qui a réalisé quelle partie (elle doit être cohérente avec l'historique git) ;
3. la procédure pour rejouer l'ensemble à partir d'un schéma qui ne contient que les tables `stg_*` peuplées, avec la liste des scripts dans l'ordre ;
4. les choix de modélisation, les justifications demandées à la partie A et les difficultés rencontrées ;
5. la citation des données : Open Food Facts, licence ODbL, date de l'extrait (voir `donnees/SOURCE.md`) ;
6. l'usage d'outils d'IA, qui est possible mais doit rester raisonné : précisez à chaque fois l'outil, l'usage et la raison.

### Règles

- Rejouabilité. Sur un schéma qui ne contient que les tables `stg_*` peuplées, l'exécution de `00_nettoyage.sql` puis des scripts suivants, dans l'ordre, doit aller jusqu'au bout sans erreur, que vos objets existent déjà ou non. Les créations de types, les corps de types, les paquetages, les triggers et les blocs PL/SQL se terminent par une ligne qui ne contient que `/`. Les scripts qui modifient des données se terminent par `COMMIT`, pour fonctionner que votre client soit en auto-commit ou non.
- Résultats réels. Les extraits présentés dans `docs/resultats.md` doivent être ceux que produisent vos requêtes. Une partie des requêtes sera réexécutée lors de la correction.
- Historique. Chaque membre du groupe fait ses commits avec son propre compte, régulièrement pendant toute la séance, avec des messages explicites. Un dépôt qui ne contient que quelques gros commits en fin de séance sera examiné avec attention.
- Oral pouvant porter sur n'importe quelle partie du rendu !

## 7. Compétences évaluées

| Critère | Binôme | Trinôme |
|---|---|---|
| A. Modèle objet | o | o |
| B. Chargement et contrôles | o | o |
| C. Requêtes C1 à C8 et notions couvertes | o | o |
| D. Arbre d'ingrédients par références | o | o |
| E. Audit de qualité par méthode | non concerné | o |
| F. Paquetage, trigger, analytique, réflexion | non concerné | o |
| Rendu : rejouabilité, README, résultats réels, historique git | o | o |

L'évaluation sera individualisée au sein d'un groupe, en fonction de l'historique git ou de l'entretien.

## 8. Conseils

- Ne passez pas plus d'1h sur le modèle avant de charger des données. Un modèle simple mais peuplé et interrogeable vaut mieux qu'un modèle parfait mais vide.
- Découpage horaire indicatif :

  | Temps | Binôme | Trinôme |
  |---|---|---|
  | 0 h 00 – 0 h 20 | Dépôt, connexion, import et vérification des `stg_*`, répartition | idem |
  | 0 h 20 – 1 h 30 | A (à deux) ; pendant ce temps, écrivez sur les `stg_*` les requêtes relationnelles qui vous donneront les résultats attendus de C et D | A (à deux) ; le 3e explore les anomalies sur les `stg_*` et prépare E5 |
  | 1 h 30 – 2 h 30 | B, puis début de C et D en parallèle | B ; le 3e écrit la méthode `anomalies` |
  | 2 h 30 – 5 h 00 | C et D en parallèle | C et D ; le 3e fait F |
  | 5 h 00 – 6 h 00 | Rejeu complet, `resultats.md`, README, tag | idem |
- Répartissez-vous le travail dès le début, sur des fichiers différents. Mettez votre travail en commun avec git, pas par copier-coller (chacun une branche). Certains fichiers sont forcément communs (`00_nettoyage.sql`, `01_types.sql`, `docs/`) : chacun y ajoute ses propres objets, et fusionnez tôt et souvent pour limiter les conflits.
- Exécutez vos fichiers comme des scripts (dans DataGrip, *Run* sur le fichier ; dans VS Code, exécution du fichier entier) et non instruction par instruction, à cause des blocs terminés par `/`.
- Rejouez toute la chaîne au moins une fois avant de poser le tag `rendu`.
- Avant de chercher longtemps sur Internet, consultez l'aide-mémoire de la section 9 : il donne la syntaxe des constructions délicates et le sens des erreurs Oracle les plus fréquentes.

## 9. Aide-mémoire : syntaxe Oracle et points délicats

Les exemples utilisent des noms génériques (`t_produit`, `t_boisson`, `produits p`, méthode `nutr`) : adaptez-les à votre modèle. Ce sont des fragments de syntaxe, pas des réponses aux questions.

### 9.1 Dans DataGrip

- Import des CSV (B.1) : exécutez d'abord `sql_fourni/00_staging.sql`, puis, pour chaque table, *clic droit sur la table > Import Data from File*. Importez **`produits.csv` en premier**, car les six autres tables ont une clé étrangère vers `stg_produits`. Dans la fenêtre d'import, vérifiez l'encodage (UTF-8), que la première ligne sert d'en-têtes et qu'une valeur vide donne `NULL`. Comptez 10 à 15 minutes pour l'ensemble, dont une à deux minutes pour `ingredients.csv`. DataGrip peut ignorer des lignes en erreur sans arrêter l'import : comparez vos comptages au tableau « Nombre de lignes attendu » de `donnees/SOURCE.md`.
- Les `CREATE TYPE`, `CREATE TYPE BODY`, paquetages, triggers et blocs `BEGIN ... END;` se terminent par une ligne qui ne contient que `/`. Exécutez le fichier entier (*Run*) ou sélectionnez le bloc complet avant d'exécuter.
- Une création de type ou de PL/SQL peut « réussir » avec des erreurs de compilation. Après chaque création, lancez la requête suivante, qui doit renvoyer zéro ligne :

  ```sql
  SELECT name, type, line, text FROM user_errors;
  ```
- `DBMS_OUTPUT` n'affiche rien tant qu'il n'est pas activé : bouton *Enable SYS.DBMS_OUTPUT* dans la barre d'outils de la console.
- DataGrip est en auto-commit par défaut : un `ROLLBACK` placé après une instruction déjà exécutée n'annule rien.
- DataGrip n'affiche par défaut que les 500 premières lignes d'un résultat. Pour le « nombre de lignes obtenues », faites un `SELECT COUNT(*)` sur votre requête plutôt que de compter les lignes affichées.
- Pour recopier un extrait dans `resultats.md`, sélectionnez les lignes du résultat et utilisez la copie au format Markdown (choix du format d'export dans la barre d'outils du résultat).

### 9.2 Types, collections, héritage (partie A)

```sql
CREATE TYPE t_nutriment  AS OBJECT (nom VARCHAR2(30), valeur NUMBER);
/
CREATE TYPE t_nutriments AS TABLE OF t_nutriment;           -- nested table
/
CREATE TYPE t_labels     AS VARRAY(30) OF VARCHAR2(200 CHAR); -- taille maximale >= 30
/
CREATE TYPE t_produit AS OBJECT (
  code VARCHAR2(30),
  nutriments t_nutriments,
  MEMBER FUNCTION nutr(p_nom VARCHAR2) RETURN NUMBER,
  MEMBER FUNCTION alerte RETURN VARCHAR2,
  MAP MEMBER FUNCTION cle RETURN NUMBER
) NOT FINAL;
/
CREATE TYPE t_boisson UNDER t_produit (sucree CHAR(1),
  OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2);
/
```

Le corps des méthodes s'écrit à part, dans un `CREATE TYPE BODY`. Dans le corps d'un sous-type, le mot-clé `OVERRIDING` est répété :

```sql
CREATE OR REPLACE TYPE BODY t_produit AS
  MEMBER FUNCTION nutr(p_nom VARCHAR2) RETURN NUMBER IS
  BEGIN
    IF nutriments IS NOT NULL THEN
      FOR i IN 1 .. nutriments.COUNT LOOP       -- parcours de la collection en PL/SQL
        IF nutriments(i).nom = p_nom THEN
          RETURN nutriments(i).valeur;
        END IF;
      END LOOP;
    END IF;
    RETURN NULL;                                -- nutriment absent
  END;
  -- ... corps des autres méthodes (alerte, cle, ...)
END;
/
CREATE OR REPLACE TYPE BODY t_boisson AS
  OVERRIDING MEMBER FUNCTION alerte RETURN VARCHAR2 IS
  BEGIN
    IF SELF.nutr('sugars') > 10 THEN RETURN 'Boisson très sucrée'; END IF;
    RETURN NULL;
  END;
END;
/
```

Si vous préférez un `SELECT ... INTO ... FROM TABLE(SELF.nutriments)`, traitez l'exception `NO_DATA_FOUND`. Sinon, appelée dans une requête SQL, la méthode renvoie `NULL` sans signaler d'erreur ; appelée en PL/SQL, elle provoque `ORA-01403`.

- **Corriger une méthode ne demande pas de tout recharger.** Un `CREATE OR REPLACE TYPE BODY` remplace le corps sans toucher aux tables ni aux données. Seule une modification de la **spécification** (`CREATE TYPE`) oblige, en pratique, à supprimer les tables et à recharger. Figez donc la spécification tôt, en déclarant dès la partie A toutes les méthodes prévues. Les trinômes y déclarent aussi `anomalies` (partie E), avec un corps provisoire qui renvoie une collection vide.
- Ordre de création : types des éléments, puis collections, puis type de base, puis sous-types, puis tables. La suppression se fait dans l'ordre inverse.
- `CREATE OR REPLACE TYPE` échoue (`ORA-02303`) si le type est déjà utilisé par un autre type ou par une table. Supprimez d'abord les dépendants, ou utilisez `DROP TYPE ... FORCE` dans `00_nettoyage.sql`.
- `00_nettoyage.sql` doit fonctionner même si les objets n'existent pas. Encadrez chaque `DROP` d'un bloc qui ignore l'erreur :

  ```sql
  BEGIN EXECUTE IMMEDIATE 'DROP TABLE produits PURGE';
  EXCEPTION WHEN OTHERS THEN NULL; END;
  /
  ```
- Utilisez la même sémantique de longueur que les tables `stg_*` (`VARCHAR2(n CHAR)`), sinon les textes accentués déclenchent `ORA-12899` (valeur trop grande).
- `MAP` renvoie un scalaire (nombre, chaîne, date) et Oracle compare ces scalaires. `ORDER` compare `SELF` à un autre objet et renvoie un nombre négatif, nul ou positif. Le sujet impose exactement une de ces deux méthodes, dans le type de base. Sans elle, `ORDER BY VALUE(p)` échoue (`ORA-22950`).
- Dans le corps d'un sous-type, une méthode héritée s'appelle `SELF.nutr(...)` (voir l'encadré de la partie A).
- Dans une méthode PL/SQL qui construit une collection, initialisez-la et agrandissez-la avant chaque affectation :

  ```sql
  res t_messages := t_messages();   -- sans initialisation : ORA-06531
  ...
  res.EXTEND;                        -- sans EXTEND : ORA-06533
  res(res.COUNT) := 'CODE_ANOMALIE';
  ```

### 9.3 Table d'objets et chargement (partie B)

```sql
CREATE TABLE produits OF t_produit (code PRIMARY KEY)
  NESTED TABLE nutriments STORE AS produits_nutriments_nt;
```

- Chaque attribut de type nested table exige une clause `NESTED TABLE ... STORE AS`, y compris un attribut déclaré dans un sous-type. Un `VARRAY` n'en a pas besoin.
- Le constructeur d'un sous-type prend **tous les attributs hérités, dans l'ordre de déclaration, puis** ceux du sous-type.
- Pour remplir une collection à partir de lignes, utilisez `CAST(MULTISET(...))` :

  ```sql
  INSERT INTO produits
  SELECT t_boisson(s.code, ...,
           CAST(MULTISET(SELECT t_nutriment(n.nutriment, n.valeur_100g)
                         FROM stg_nutriments n WHERE n.code = s.code) AS t_nutriments),
           CASE WHEN (SELECT n.valeur_100g FROM stg_nutriments n
                      WHERE n.code = s.code AND n.nutriment = 'sugars') > 5
                THEN 'O' ELSE 'N' END)
  FROM stg_produits s
  WHERE s.famille = 'BOISSON';
  ```

  Si la sous-requête ne renvoie aucune ligne, la collection est **vide**, pas `NULL`. Une sous-requête scalaire (entre parenthèses, utilisée comme une valeur) qui renvoie plusieurs lignes déclenche `ORA-01427`.
- Écrivez un `INSERT` par type : un seul `INSERT` dont un `CASE` renvoie des sous-types différents peut être refusé.
- Terminez le script de chargement par `COMMIT`.

### 9.4 Requêtes sur le modèle objet (partie C)

| Besoin | Syntaxe | Piège |
|---|---|---|
| Appeler une méthode | `p.nutr('sugars')`, `p.alerte()` | Alias obligatoire, parenthèses obligatoires même sans argument |
| Obtenir l'objet d'une ligne | `VALUE(p)` | `p` seul désigne la ligne, pas l'objet |
| Tester le type | `VALUE(p) IS OF (t_boisson)` | Inclut les sous-types de `t_boisson` |
| Instances du type de base seulement | `VALUE(p) IS OF (ONLY t_produit)` | Sans `ONLY`, tous les produits répondent vrai |
| Lire un attribut d'un sous-type | `TREAT(VALUE(p) AS t_boisson).sucree` | Vaut `NULL` si l'objet n'est pas une boisson |
| Comparer le type de deux objets | `SYS_TYPEID(VALUE(a)) = SYS_TYPEID(VALUE(b))` | Utile en F.1 (« même type d'objet ») |
| Trier des objets | `ORDER BY VALUE(p)` | Utilise votre méthode `MAP` ou `ORDER` |
| Déplier une collection | `FROM produits p, TABLE(p.nutriments) n` | Les produits dont la collection est vide disparaissent ; pour les garder : `TABLE(p.nutriments) (+)` |
| Élément d'une collection de scalaires | `l.column_value` | Une collection de `VARCHAR2` n'a pas d'autre nom de colonne |
| Nombre d'éléments | `CARDINALITY(p.nutriments)` | Pour une collection `NULL`, et selon la documentation d'Oracle pour une collection vide, renvoie `NULL` et non 0 : écrivez `NVL(CARDINALITY(...), 0)` |
| Tester si une collection est vide | `p.nutriments IS EMPTY`, `IS NOT EMPTY` | Réservé aux nested tables |
| Agréger les éléments d'une collection | `SELECT AVG(n.valeur) FROM TABLE(p.nutriments) n` (sous-requête), ou `GROUP BY` après dépliage | |

Autres points utiles pour les questions de la partie C :

- Top N : `ORDER BY ... FETCH FIRST 5 ROWS ONLY`. Avec `FETCH FIRST 5 ROWS WITH TIES`, tous les ex æquo du 5e rang sont gardés.
- Top N **par groupe** (C1) : numérotez dans une sous-requête, puis filtrez :

  ```sql
  SELECT * FROM (
    SELECT ..., ROW_NUMBER() OVER (PARTITION BY groupe ORDER BY sucres DESC, code) AS rn
    FROM ...)
  WHERE rn <= 5;
  ```

  `ROW_NUMBER` départage les ex æquo arbitrairement (ici par le code), alors que `RANK` les garde tous.
- Un alias de colonne défini dans le `SELECT` n'est utilisable ni dans le `WHERE` ni, avant Oracle 23ai, dans le `GROUP BY`. Répétez l'expression ou passez par une sous-requête.
- Médiane (C5) : la fonction d'agrégation `MEDIAN(expr)`, ou `PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY expr)`.
- Afficher à la fois le nombre total et 10 lignes (C3) : `COUNT(*) OVER ()` donne sur chaque ligne le nombre total de lignes du résultat, avant `FETCH FIRST`.
- Pourcentages (C2) : divisez par une sous-requête qui compte la population de référence, et filtrez les groupes avec `HAVING`, pas avec `WHERE`.
- Chaînes (C4) : `INSTR(marques, ',')` vaut 0 s'il n'y a pas de virgule. Pensez à ce cas avant d'utiliser `SUBSTR`. En Oracle, la chaîne vide `''` est `NULL`.
- « Sans additif renseigné » (C4) : si les additifs sont une collection de votre modèle, `NOT EXISTS (SELECT 1 FROM TABLE(p.additifs))` ; sinon, `NOT EXISTS` sur `stg_additifs`.

### 9.5 Références et requêtes hiérarchiques (partie D)

```sql
CREATE TABLE ingredients OF t_ingredient (
  PRIMARY KEY (code, ing_no),
  SCOPE FOR (produit) IS produits,
  SCOPE FOR (parent)  IS ingredients
);
```

- `REF(x)` donne la référence de l'objet de la ligne d'alias `x` : `(SELECT REF(p) FROM produits p WHERE p.code = s.code)`.
- Les références aux parents se chargent en deux temps : `INSERT` de tous les ingrédients avec `parent` à `NULL`, puis `UPDATE ... SET i.parent = (SELECT REF(pa) FROM ingredients pa WHERE ...)`. En effet, un parent doit exister dans la table avant qu'on puisse le référencer.
- Navigation : `i.produit.nom` suit la référence implicitement ; `DEREF(i.parent)` renvoie l'objet référencé. Avec une référence `NULL`, le résultat est `NULL`, sans erreur.
- Requête hiérarchique :

  ```sql
  SELECT LEVEL, LPAD(' ', 2 * (LEVEL - 1)) || i.texte AS ingredient
  FROM ingredients i
  START WITH i.parent IS NULL AND i.code = '...'              -- racines
  CONNECT BY PRIOR i.code = i.code AND PRIOR REF(i) = i.parent  -- PRIOR : côté parent
  ORDER SIBLINGS BY i.rang;                                     -- tri parmi les frères
  ```

  `LEVEL` vaut 1 pour les racines. `ORDER SIBLINGS BY` trie les frères sans casser l'arborescence, alors qu'un `ORDER BY` ordinaire la mélange. `CONNECT_BY_ROOT expr` donne la valeur de `expr` pour la racine de chaque ligne, et `SYS_CONNECT_BY_PATH(texte, '/')` le chemin depuis la racine. Gardez la condition sur le code dans `CONNECT BY` (voir l'encadré de performance de la partie D).

### 9.6 Parties E et F (trinômes)

- `TABLE(p.anomalies())` exige que la méthode renvoie un type collection **SQL** (créé par `CREATE TYPE`), pas un type déclaré dans un paquetage.
- Un paquetage se compose d'une spécification et d'un corps, chacun terminé par `/` :

  ```sql
  CREATE OR REPLACE PACKAGE pkg_nutri AS
    FUNCTION score_maison(p_code VARCHAR2) RETURN NUMBER;
  END pkg_nutri;
  /
  CREATE OR REPLACE PACKAGE BODY pkg_nutri AS
    FUNCTION score_maison(p_code VARCHAR2) RETURN NUMBER IS
      v_p t_produit;
    BEGIN
      SELECT VALUE(p) INTO v_p FROM produits p WHERE p.code = p_code;
      RETURN ...;                     -- votre formule, à partir de v_p.nutr(...)
    EXCEPTION
      WHEN NO_DATA_FOUND THEN RETURN NULL;
    END;
  END pkg_nutri;
  /
  ```
- Parcourir le résultat d'une requête dans un bloc anonyme : `FOR r IN (SELECT ... FROM audit_modifs) LOOP DBMS_OUTPUT.PUT_LINE(r.code || ' ' || ...); END LOOP;`.
- Un nutriment absent vaut `NULL`, et toute comparaison avec `NULL` est fausse : `nutr('sugars') > nutr('carbohydrates')` ne signale rien si les glucides manquent, ce qui est le comportement demandé. N'utilisez pas `NVL(..., 0)` dans ces règles : vous créeriez de fausses anomalies.
- Trigger sur une table d'objets : `AFTER UPDATE OF nutriscore ON produits FOR EACH ROW`, avec `:OLD.nutriscore` et `:NEW.nutriscore`. Utilisez `USER` pour l'utilisateur et `SYSTIMESTAMP` pour la date et l'heure.
- `SYS_REFCURSOR` : la fonction fait `OPEN c FOR SELECT ...; RETURN c;`. Pour afficher le résultat, parcourez le curseur dans un bloc anonyme (`LOOP FETCH c INTO ...; EXIT WHEN c%NOTFOUND; ... END LOOP;`) avec `DBMS_OUTPUT`.
- Fenêtrage : `RANK() OVER (PARTITION BY nutriscore ORDER BY sucres DESC)`, `NTILE(4) OVER (ORDER BY ...)`, `AVG(x) OVER (PARTITION BY ...)`. Une fonction de fenêtrage ne peut pas figurer dans un `WHERE` : filtrez dans une requête englobante.
- Plan d'exécution :

  ```sql
  EXPLAIN PLAN FOR SELECT ...;
  SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
  ```

### 9.7 Erreurs fréquentes

| Erreur | Cause habituelle |
|---|---|
| `ORA-04063` type body ... comporte des erreurs | Corps de type invalide : consultez `user_errors` |
| `PLS-00201` l'identificateur ... doit être déclaré | Méthode héritée appelée sans `SELF` dans un sous-type, ou nom mal orthographié |
| `ORA-00904` identificateur non valide | Méthode appelée sans alias (`nutr(...)` au lieu de `p.nutr(...)`), ou sans parenthèses |
| `ORA-02303` impossible de supprimer ou remplacer un type ayant des dépendants | Supprimez d'abord les tables et sous-types, ou `DROP TYPE ... FORCE` |
| `ORA-12899` valeur trop grande pour la colonne | Longueur en octets au lieu de caractères (`VARCHAR2(n CHAR)`) |
| `ORA-01427` sous-requête ramenant plusieurs lignes | Sous-requête scalaire mal filtrée (oubli de la condition sur le code ou le nutriment) |
| `ORA-06531` / `ORA-06533` | Collection PL/SQL non initialisée, ou affectation sans `EXTEND` |
| `ORA-22950` impossible d'ordonner des objets sans méthode MAP ou ORDER | `ORDER BY VALUE(p)` sans méthode de comparaison |
| Requête qui ne se termine pas | `CONNECT BY` sans la condition sur le code (partie D), ou produit cartésien (jointure oubliée) |
