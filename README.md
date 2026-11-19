# TP BDA — Nutri Détective

**Master 1 Informatique — Groupe 6**

## 1. Membres du groupe

- Lydia Ainouche
- Sofia Ait-Oucheggou

## 2. Répartition du travail

| Membre | Travail réalisé |
|---|---|
| Lydia Ainouche | Partie A : questions 1, 3 et 5 (collections, méthodes et stockage). Partie B : question 2 (chargement des données). Partie C : requêtes C1 à C8. |
| Sofia Ait-Oucheggou | Partie A : question 2 (héritage) 4. Partie B : questions 1 et 3 (importation et contrôles). Partie D : modélisation et interrogation des ingrédients. |

Le travail a été réalisé sur des branches GitLab individuelles, puis regroupé dans le dépôt commun.

## 3. Organisation du projet

| Fichier | Description |
|---|---|
| `sql/00_nettoyage.sql` | Suppression des objets créés par le projet |
| `sql/01_types.sql` | Définition des types objets, collections, sous-types et méthodes |
| `sql/02_tables.sql` | Création de la table objet et de ses contraintes |
| `sql/03_chargement.sql` | Chargement des produits depuis les tables `stg_*` |
| `sql/04_controles.sql` | Vérification du chargement et des collections |
| `sql/05_requetes.sql` | Requêtes C1 à C8 sur le modèle objet |
| `sql/06_ingredients.sql` | Modèle, chargement, contrôles et requêtes de la partie D |
| `docs/modele.md` | Diagramme Mermaid des types objets |
| `docs/resultats.md` | Résultats et observations des parties B, C et D |
| `donnees/SOURCE.md` | Origine, licence et informations sur les données |

## 4. Procédure d'exécution

Le projet utilise Oracle Database et a été développé avec DataGrip.

Les tables intermédiaires `stg_*` doivent être créées et remplies avant l'exécution des scripts du projet. Le fichier `sql_fourni/00_staging.sql` permet de créer ces tables si nécessaire.

À partir d'un schéma contenant uniquement les tables `stg_*` peuplées, exécuter les scripts dans cet ordre :

1. `sql/00_nettoyage.sql`
2. `sql/01_types.sql`
3. `sql/02_tables.sql`
4. `sql/03_chargement.sql`
5. `sql/04_controles.sql`
6. `sql/05_requetes.sql`
7. `sql/06_ingredients.sql`

Dans DataGrip, les fichiers doivent être exécutés comme des scripts complets, notamment pour les blocs PL/SQL terminés par `/`.

Le script de nettoyage est destiné à supprimer uniquement les objets du projet, sans toucher aux tables `stg_*`.

Les scripts de chargement doivent se terminer par un `COMMIT` afin de conserver les modifications.

**Point à vérifier avant le rejeu :** les fichiers de création et de chargement utilisent actuellement `produit` au singulier, tandis que les requêtes de la partie C utilisent `PRODUITS` au pluriel. Ces noms doivent être harmonisés dans les scripts.

## 5. Choix de modélisation

### 5.1 Types objets et héritage

Le modèle repose sur un type principal `t_produit`, déclaré `NOT FINAL`. Il représente les informations communes à tous les produits : code-barres, nom, marques, quantité, Nutri-Score, groupe NOVA, catégorie précise, complétude, nutriments et additifs.

Trois sous-types ont été créés avec `UNDER` :

- `t_boisson` pour les boissons ;
- `t_laitier` pour les produits laitiers ;
- `t_snack` pour les snacks.

Les produits des familles VIANDE et AUTRE sont directement représentés par des instances de `t_produit`.

Chaque sous-type possède un attribut spécifique :

**Boissons — `sucree`**

L'attribut vaut `'O'` lorsque la teneur en sucres dépasse 10 g pour 100 g et `'N'` dans le cas contraire.

**Produits laitiers — `allege`**

Cet attribut est prévu pour indiquer si un produit laitier est allégé. Dans la version actuelle du script de chargement, il est initialisé à `NULL`. Sa règle de calcul reste donc à finaliser.

**Snacks — `sale`**

L'attribut vaut `'O'` lorsque la teneur en sel dépasse 1,5 g pour 100 g et `'N'` dans le cas contraire.

L'héritage permet de conserver les attributs communs dans le type principal tout en ajoutant les caractéristiques propres à chaque famille.

### 5.2 Choix des collections

**NESTED TABLE — `t_nutriments`**

Les nutriments sont représentés par une collection `t_nutriments`, contenant des objets `t_nutriment` composés d'un nom et d'une valeur.

Le choix d'une `NESTED TABLE` permet de gérer plusieurs nutriments par produit et de les interroger individuellement avec `TABLE()`.

**VARRAY — `t_additifs`**

Les additifs sont stockés dans un `VARRAY(30)` de chaînes de caractères.

Ce choix est adapté aux données, car un produit possède au maximum 30 additifs. Il permet de regrouper directement les additifs dans l'objet produit.

### 5.3 Méthodes d'objets

**Méthode `nutr(p_nom)`**

Cette méthode recherche un nutriment dans la collection du produit et retourne sa valeur. Si le nutriment n'est pas présent, elle renvoie `NULL`.

Elle permet notamment d'accéder aux valeurs de `sugars`, `salt` et `energy-kcal`.

**Méthode `alerte()`**

La méthode `alerte()` est déclarée dans le type de base et redéfinie dans les sous-types `t_boisson` et `t_snack`.

Les règles utilisées sont :

- Pour une boisson : afficher une alerte lorsque la teneur en sucres dépasse 10 g/100 g.
- Pour un snack : afficher une alerte lorsque la teneur en sel dépasse 1,5 g/100 g.
- Pour les autres produits : la méthode héritée retourne `NULL`.

Cette redéfinition permet d'utiliser la liaison dynamique : un appel à `p.alerte()` exécute la méthode correspondant au type réel de l'objet.

**Méthode `MAP cle()`**

Nous avons choisi une méthode `MAP` plutôt qu'une méthode `ORDER` afin de comparer les produits à partir d'une valeur numérique unique.

Le critère retenu est la valeur énergétique du produit, obtenue avec `nutr('energy-kcal')`.

La méthode retourne :

`NVL(SELF.nutr('energy-kcal'), 0)`

Si l'énergie est absente, la valeur utilisée pour le classement est donc 0.

Ce choix permet de trier directement les objets avec `ORDER BY VALUE(p)` sans écrire une comparaison explicite entre deux produits.

### 5.4 Stockage des objets

Les produits sont stockés dans une table d'objets créée avec `CREATE TABLE ... OF t_produit`.

Cette table contient les instances du type de base ainsi que celles des trois sous-types.

Les contraintes définies comprennent :

- Une clé primaire sur le code-barres.
- Une contrainte imposant un nom non nul.
- Une vérification du Nutri-Score entre A et E.
- Une vérification du groupe NOVA entre 1 et 4.
- Une vérification de la complétude entre 0 et 100.

La collection `nutriments` possède une table de stockage associée, `nt_nutriments`.

## 6. Difficultés rencontrées

**Modification des types objets**

Certaines modifications de types ont provoqué l'invalidation d'objets dépendants et des erreurs `ORA-04063`. Nous avons utilisé les informations de compilation Oracle pour comprendre ces erreurs.

**Gestion des collections**

L'utilisation de `CARDINALITY()` sur la collection d'additifs a entraîné une erreur `ORA-00932`. Nous avons adapté la requête en utilisant `TABLE()` et `NOT EXISTS` pour rechercher les produits sans additif renseigné.

**Travail sur un schéma partagé**

Le schéma Oracle étant partagé entre les membres du groupe, certaines opérations de modification ont nécessité une coordination afin d'éviter les conflits et les verrouillages.

**Travail collaboratif avec GitLab**

Le développement sur plusieurs branches a nécessité la récupération et l'intégration des modifications, tout en conservant les fichiers propres à chaque membre.

## 7. Source des données

Les données proviennent de **Open Food Facts**, une base de données collaborative consacrée aux produits alimentaires.

- **Source :** https://world.openfoodfacts.org
- **Licence :** Open Database License (ODbL)
- **Date de l'extrait :** [À compléter depuis `donnees/SOURCE.md`]
- **Nombre de produits :** 20 000

Le jeu de données comprend également les informations relatives aux nutriments, ingrédients, additifs, allergènes, labels et catégories.

Les données d'origine n'ont pas été modifiées.

## 8. Utilisation d'outils d'intelligence artificielle

**Outil :** ChatGPT (OpenAI).

**Utilisations :**

- Explication de certaines notions Oracle objet-relationnelles, notamment les collections, les méthodes d'objets et le polymorphisme.
- Aide à la compréhension des erreurs Oracle rencontrées pendant le développement.
- Aide à la rédaction et à la présentation de la documentation Markdown, notamment du diagramme Mermaid et des commentaires de résultats.

**Raison :** faciliter la compréhension des fonctionnalités techniques, identifier les causes possibles des erreurs et améliorer la lisibilité de la documentation.

Les résultats présentés dans le projet proviennent des exécutions réalisées sur Oracle avec DataGrip.

## 9. Documentation

Les documents complémentaires du projet sont :

- `docs/modele.md` : diagramme du modèle objet-relationnel.
- `docs/resultats.md` : résultats des contrôles et des requêtes des parties B, C et D.
- `donnees/SOURCE.md` : informations sur l'origine des données.