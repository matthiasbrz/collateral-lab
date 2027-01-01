# Journal

## 2026-08-13 - J1 : poser le cadre
- Fait : dépôt public créé, outillage installé, .gitignore et README v0 écrits, 2 commits poussés, configuration de ces éléments sur 2 PCs.
- Coincé : Rédaction de la partie 'Gouvernance' dans le README.
- Demain : Git pour de vrai - 3 branches, 1 PR fusionnée, 1 conflit provoqué et résolu.

## 2026-08-14 — J2 : Git pour de vrai
- Fait : 1 PR ouverte, relue et fusionnée ; 1 conflit provoqué et résolu à la main ; graphe lu.
- Un conflit de fusion, avec mes mots : Un conflit de fusion est un problème survenant lors de la modification distincte d'un même fichier deux la part de deux ou plus branches au même instant T, sans merging en amont des chemins. Cela survient lorsque la Pull Request d'une branche a été fusionné, mais pas celle de la seconde branche.
- Coincé : Lecture du graph, la scission de la branche OK, mais à quel moment les deux branches se rejoignent précisement. Cela m'a demandé un peu plus de temps.
- Demain : charger et profiler — un seul département.

## 2026-08-17 - J4 : Table de faits
- Fait : 1 PR ouverte (feat/staging), deux tables SQL créées (stg_mutations et stg_mutations_filtrees), fixation de la granularité, règles de filtrage explicites, documentation règles filtrage rédigée (nombre de lignes écartées par filtre), calcul prix m2 entre seuil justifié p1/p99
- Coincé : plus de temps prévu passé sur la génération des tables SQL et le receuil des métriques (temps total de la journée = environ 120 minutes)
- Demain : début génération tables dimensions

## 2026-08-18 - J5 : La dimension qui bouge
- Fait : 1 PR ouverte (feat/dim-commune), une table SQL créée (dim_commune), contrôle de la jointure / du grain, analyse des codes non-appariés
- Coincé : RAS
- Demain : La première fenêtre
- Note SCD2 : Entre le 2 janvier 2024 et le 1er janvier 2025, 110 communes ont fusionné pour former 46 communes nouvelles, 8 ont changé de nom, une communne créée en 2016 à été rétablie en 5 communes distinctes. Entre le 2 janvier 2025 et le 1er janvier 2026 : aucune commune nouvelle, la loi interdisant de modifier le périmètre des circonscriptions dans l'année précédant un scrutin - les municipales tombaient en mars 2026. Mais 19 changements de nom et 40 suppressions de communes déléguées. La volatilité de cette dimension obéit au calendrier éléctoral. Une année à zéro fusion ne signifie pas une dimension stable, elle signifie une dimension sous contrainte légale temporaire - et 2027 rattrapera le retard.

## 2026-08-19 - J6 : La première fenêtre
- Fait : 1 PR ouverte (feat/agregats), 4 tables SQL créées (agg_prix_m2_mensuel, glissant, evolution, mart_prix_m2_reference)
- Coincé : Point de contrôle S1 (erreur attendue à "dim_commune", obtenue dès table "raw_mutations")
- Demain : Début S2 (SQL analytique, toutes les fonctions de fenêtrage sortent de ce projet)

## 2026-08-20 - S2-J1 : Solder la dette
- Fait : 1 PR ouverte (chore/dette-s1), 1 table SQL créée (00_raw_mutations.sql, remplace src/load.py), 7 tables SQL renommées (01_dim_commune.sql, 02_stg_mutations.sql, 03_mutations_filtrees.sql, 04_agg_prix_m2_mensuel.sql, 05_agg_prix_m2_glissant.sql, 06_agg_prix_m2_evolution.sq, 07_mart_prix_m2_reference.sql), automatisation du téléchargement des sources. Refactoring réussi : la structure change, le résultat non
- Coincé : Passé pas mal de temps à corriger les anomalies de la nouvelle version de src/download.py et src/build.py
- Demain : S2-J2 (Les tests, à la main)

## 2026-08-21 - S2-J2 : Les tests, à la main
- Fait : 1 PR ouverte (feat/tests), 5 tests SQL mis en place (unicité, non-nullité, plage de valeurs, cohérence de l'entonnoir, intégrité référentielle), exécution des tests puis casse volontaire pour découvrir l'effet produit. Notes : Aujourd'hui rien ne relis un test à un modèle. Une nouvelle table peut bien être ajoutée sans qu'aucun mécanisme de réclame de test. La mise en place des tests est répétitive (exemple 02_non_nullite avec IS NULL), un bloc par colonne. La convention "zero ligne" se reconstruit à la main à chaque fois (le WHERE ... > 0 externe, le IS NULL explicite, le coalesce), une règle qu'on réimplémente est une règle qu'on finira par oublier. Enfin aucun ordre de dépendance, le harnais exécute par ordre alphabétique et non selon le graphe des modèles.
- Coincé : RAS
- Demain : S2-J3 (Le SQL qu'on n'apprend pas en formation)

## 2026-08-22 - S2-J3 : Le SQL qu'on n'apprend pas en formation
- Fait : 1 PR ouverte (feat/analyses), 6 tests SQL mis en place, définis par une question métier et non une description technique (exemple : "Quelles communes sont les plus actives ?", et non "Requête de classement avec QUALIFY"). Un bug de cadre de produit pas une erreur, il produit un autre indicateur.
- Coincé : RAS
- Demain : S2-J4 (Repos)

## 2026-08-24 - S2-J4 : Lire un plan d'exécution
- Fait : 1 PR ouverte (feat/performance), tests de performance SQL mis en place, lecture de plans d'executions (EXPLAIN / EXPLAIN ANALYZE), analyse du cout par etape, cout estime vs. cout reel. Modification de requetes et calcul avant/apres
- Coincé : Lecture du plan via terminal (ne pas utiliser con.sql(".."), mais print(con.execute("EXPLAIN ANALYZE <requete>").fetchone()[1]))
- Demain : S2-J5 (Le transfert en mission)

## 2026-08-25 - S2-J5 : Lire un plan d'exécution
- Fait : Lecture uniquement. Note : Plan passé de "TABLE ACCESS FULL" à "INDEX RANGE SCAN", gain non mesuré faute d'accès aux statistiques d'exécution.
- Coincé : Impossible d'utiliser la quasi-totalité des commandes attendues dans l'environnement client
- Demain : S2-J6 (Fiabilité, limites, contrôle)

## 2026-08-26 - S2-J6 : Fiabilité, limites, contrôle
- Fait : 1 PR ouverte (feat/fiabilite), génération d'indicateurs de fiabilite (écart interquartile), clone de zero du projet
- Coincé : RAS
- Demain : S3(Python d'ingéniere)-J1

## 2026-08-28 - S3-J1 : L'outillage qui attrape les fautes
- Fait : Point zéro Ruff : 4 erreurs sur 12 fichiers, dont 0 de la famille F. Les règles F n'auraient attrapé aucune de mes trois fautes de la semaine dernière. Le lint garantit la forme, pas la correction. Trois colonnes ou tables orphelines découvertes en deux jours : ecart_interquartile calculée et jamais publiée, ref_seuils_dispersion que rien ne consomme, evolution_pct sans spécification de nullabilité. Un alias SQL mal orthographié survit à tous les outils Python. Cause commune : rien ne relie un modèle à ses colonnes ni à ses tests.
- Coincé : Détecter la faute de frappe dans la génération des tables, mettre en place les modules corrigées après check ruff
- Demain : S3-J2 (Découper le script en modules)

## 2026-08-28 - S3-J2 : Découper le script en modules
- Fait : Découpage (src/collateral/ : config (constantes), journal (journalisation), db (connexion), sql (execution), controle (signature), download (sources), + 5 points d'entree. build.py : 38 lignes,orchestration seule. Paquet installable en mode editable (disposition src).)
- Coincé : Perdu dans l'arborescence du projet. Un fragment de phrase répété dans plusieurs descriptions de modules est un module non extrait. Quatre de mes sept descriptions commençaient par « il configure une connexion à l'entrepôt » : db.py s'est trouvé tout seul. Un chemin calculé par comptage de niveaux est un couplage caché entre un fichier et l'arborescence. Invisible pour le linter, invisible pour les six tests de données, et il a provoqué l'écriture de 24 Mo au mauvais endroit. Ruff a validé un fichier contenant deux affectations de la même constante. F811 ne couvre pas les variables de module. Deuxième démonstration de la semaine que le lint garantit la forme, pas la correction. Le découpage lui-même n'a produit aucune régression. Tout le temps perdu l'a été en diagnostic, pas en conception.
- Demain : S3-J3 (pytest — tester des fonctions, pas des données)

## 2026-08-29 - S3-J3 : pytest — tester des fonctions, pas des données
- Fait : 1 PR ouverte (feat/tests-unitaires), distinction entre tests de données et tests unitaires, génération des tests unitaires.
- Coincé : RAS
- Demain : Repos
- Différence entre test de données et test unitaire : Un test de données demande : le contenu de l'entrepôt est-il correct ? Il a besoin d'une base construite. Un test unitaire demande : cette fonction fait-elle ce qu'elle prétend ? Il n'a besoin de rien.
- La fonction la plus difficile à tester : sources_manquantes, avant paramétrage.
- La logique métier est en SQL et non en Python : les tests unitaires couvrent la "plomberie", les tests de données couvrent le métier, et rien ne relie encore les deux.
- Le bug de RACINE d'hier est passé sous les six tests de données. Un test unitaire d'une ligne l'aurait attrapé.
- Un test non collecté ne rate pas, il n'existe pas. pytest --collect-only -q est le seul contrôle qui le détecte.

## 2026-08-31 - S3-J4 : Le message, et la dette
- Fait : 1 PR ouverte puis supprimée (test/casse-volontaire), vérification clonage dépôt via script powershell (cas succès et cas avec erreurs)
- Coincé : RAS
- Demain : S2-J5 (Échouer proprement)

## 2026-09-03 - S4-J1 : Installer dbt sans rien casser
- Fait : 1 PR ouverte (feat/dbt), installation dbt-duckdb, création projet dbt dans sous-dossier dépôt "/transform", génération "dbt_project.yml", écriture profil, validation avec "dbt debug", dbt Fundamentals (partie 1, ce qu'est un modèle, ce qu'est un graph de dépendances), déclaration d'une seule source dans "sources.yml" : "raw_mutations"
- Coincé : RAS
- Demain : S4-J2 (Le premier modèle porté)


## 2026-09-05 - S4-J3 : Déclarer un test au lieu de l'écrire
- Fait : Déclaration de tests en dbt, comparaison avec tests existants python
- Coincé : RAS
- Demain : Repos
- Notes : 
Test maison	Devient	Reste
01_unicite	unique + not_null	la clé composite du mart — pas de test natif
02_non_nullite	not_null, entièrement	—
03_plage_prix_m2	—	singulier, ou accepted_range de dbt-utils
04_coherence_entonnoir	—	singulier, deux modèles à la fois
05_integrite_referentielle	relationships, entièrement	—
06_coherence_evolution	—	singulier, invariant conditionnel
- Concernant la déclaration de tests en YAML : le test vis a côté de la colonne qu'il protège, dans le fichier qu'on modifie quand on change cette colonne. "dbt test --select stg_mutations" teste un modèle précis, ce que mon harnais ne savait pas faire. Un seuil de tolérence documenté remplace un binaire vert/rouge. Mon test Python ne surveillait l'intégrité référentielle qu'à la sortie, jamais à l'entrée.

## 2026-09-08 - S4-J5 : Réconcilier, et décider
- Frontière : Python amène la donnée jusqu'à l'entrepôt et garanti qu'elle est complète. dbt transforme ce qui est déjà dans l'entrepôt et prouve que le résultat tient.
Script | Camp | Pourquoi
00_raw_mutations | Python | chargement d'un fichier, pas une transformation
01_dim_commune | les deux | il charge un CSV et filtre 'TYPECOM' et renomme
02 à 08 | dbt | transformations pures
- Future évolution : 01 doit être découper en deux. Un chargement brut 'raw_communes' côté Python, et un modèle 'dim_commune' côté dbt.
- Frictions : 
    ref_seuils_prix_m2 : sql/03 crée deux tables en recopiant le bloc de filtres. dbt l'interdit - un fichier, une relation. Le portage supprimera la duplication. 
    La configuration vit à deux endroits : config.py côté Python, et des littéraux en dur dans le SQL - chemins, seuil de cinq transactions. Côté dbt, c'esr '{{ var() }}. Deux sources de vérité restent deux sources de vérité.
    L'ordre d'exécution : build.py le numérote, dbt le déduit. Après bascule, les préfixes 00_ à 08_ disparaissent - sauf pour le seul script qui reste côté Python.
Ce que dbt a supprimé de mon code, sur les deux modèles portés : les 'CREATE OR REPLACE TABLE', la numérotation des fichiers, l'ordre d'exécution explicite, et deux des six assertions de test.
Ce qu'il ne remplace pas - la liste honnête :
    - le téléchargement, le contrôle d'intégrité, tout ce qui touche le réseau et le disque ;
    - trois tests de données sur six, qui restent du SQL singulier ;
    - la signature de non-régression, qui n'est pas un test de données mais un contrôle de refactoring ;
    - le tracé de la frontière lui-même, qui est une décision et le restera.
La frontière écrite avant le portage a fait apparaître un découpage que le portage seul n'aurait pas révélé - 01_dim_commune fait trois choses.

## Bilan Horaire à Semaine 20
Les durées du journal comptent toute la séance, lecture comprise (règle du 19/11), fusion et garde de publication comprises (règle du 03/12) : leurs minutes ouvrent la ligne du lendemain. Les corrections, elles, sont comprises dans la durée de la séance qui les fait : « corrections du Jn : PR n°…, comprises », sans minutes à part (règle du 17/12).

| Semaine | Roadmap | POC | Total | Plafond |
|---|---|---|---|---|
| S1 | ~12 h | - | 12 h | 11 h |
| S2 | 9-10 h | ~5 h | ~15 h | 11 h |
| S3 | ~15 h | ~5 h | ~20 h | 11 h |
| S4 | ~9 h | pause | ~9 h | 10 h + 5 h |
| S5 | ~7 h | pause | ~7 h | 10 h |
| S6 | ~6 h | pause | ~6 h | 10 h |
| S7 | ~5 h | pause | ~5 h | 7 h |
| S8 | ~6 h | pause | ~6 h | 10 h |
| S9 | ~7 h 30 | pause | ~7 h 30 | 10 h |
| S10 | ~9 h 20 | arrêté | ~9 h 20 | 10 h |
| S11 | ~8 h 35 | arrêté | ~8 h 35 | 10 h |
| S12 | ~5 h 18 | arrêté | ~5 h 18 | 10 h |
| S13 | ~4 h 31 | arrêté | ~4 h 31 | 10 h |
| S14 | ~3 h 27 | arrêté | ~3 h 27 | 10 h |
| S15 | ~3 h 39 | arrêté | ~3 h 39 | 10 h |
| S16 | ~4 h 08 | arrêté | ~4 h 08 | 10 h |
| S17 | ~3 h 57 | arrêté | ~3 h 57 | 10 h |
| S18 | ~4 h 09 | arrêté | ~4 h 09 | 10 h |
| S19 | ~3 h 42 | arrêté | ~3 h 42 | 10 h |
| S20 | ~2 h 56 | arrêté | ~2 h 56 | 10 h |

Réserve S16 : ses durées s'arrêtaient au commit, sans la fusion ni la garde de publication, 3 à 5 min par séance : 18 à 30 min de plus que ~4 h 08.

## 2026-09-14 - S5-J4 : La fraîcheur des sources
Notes : 
   |   'date_calcul' dans 'ref_seuils_prix_m2'   |   'charge_le' dans 'raw_mutations'
Prétend |   figer une borne de référence   |   enregistrer un événement de chargement
Enregistre en réalité |   la date du dernier build   |   la date du dernier chargement
Ecart entre les deux |   total   |   nul

## 2026-09-16 - S5-J6 : Contrôle S5 et cap sur le 10 octobre
Point de contrôle S5 :
Critère | Etat | Date
'comparer()' existe, testé, calibré sur une mesure connue | atteint | 10/09
La duplication des filtres a disparu du projet | atteint | 11/09
'dim_commune' coupée selon la frontière ingestion/transformation | atteint | 12/09
Fraîcheur déclarée, seuils justifiés par le rythme semestriel | atteint | 14/09
Documentation publique, accessible sans authentification | atteint | 15/09
Le rituel utilise 'dbt build' | atteint | 14/09
Cinq modèles portés quatre prouvés identiques par outil | atteint | 12/09

Constats :
 - Un test a cessé d'exister pendant huit minutes le 12/09 sans qu'aucun contrôle ne le voie.
'Found 20 data tests' au lieu de 21, un avertissement, et "Completed successfully".
Quatorzième objet inerte, et le premier produit par l'outil censé les empêcher.
 - 'transform/.user.yml' était versionné depuis onze jours. Sorti de l'index le 4 septembre,
revenu par un 'git add -A'. Troisième artefact d'outil ramassé de la même façon après
'egg-info' et 'logs/'.
 - 'docs/plans/profil.json' et le fichier 'collateral-lab' à la racine sont suivis par Git.
Deux artefacts générés dans l'historique des sources, découverts par accident hier.
 - 'ref_seuils_prix_m2' reste non déterministe. Issue ouverte le 11, démonstration obtenue
le 12 : deux signatures différentes à vingt-quatre heures d'écart, sans modification de code.

Une vérification qui ne peut pas distinguer deux hypothèses n'est pas une vérification.
Le chemin de la base semblait validé depuis le 3 septembre ; le contrôle proposé donnait
le même résultat dans les deux cas. Seul le test de clone, qui change les conditions d'exécution,
l'a relevé.

## 2026-09-18 - S6-J2 : 
 - Le défaut a été reproduit sur commande avant correction. Dix exécutions, une seule signature,
 quatre hypothèses écartées par une seule mesure.
 - 'current_date' dans une table de référence enregistrait la date du dernier build, jamais
 un figement. Le figement réel des bornes par millésime reste l'affaire de la semaine 10.
 - Deux références en dur dans un modèle qui rendait les bonnes données et passait dbt run.
 Dix-septième objet du même motif : le résultat était juste, le graphe faux.
 - Le contrôle qui l'a vu couvre 'JOIN' depuis le 11 septembre seulement. Elargi trois
 jours avant d'en avoir besoin.

## 2026-09-19 - S6-J3 : Le mart, et le reliquat
Dix modèles sous dbt. Neuf prouvés identiques par signature à leur implémentation
d'origine. Le dixième, 'int_mutations_perimetre', n'a pas d'équivalent Python : il
n'existait pas avant le 11 septembre, son contenu était dupliqué dans deux CTE du même
script. Il est vérifié par la colonne 'mutations_perimetre' de 'ref_seuils_prix_m2' - 47
609 des deux côtés.
Deux feuilles assumées : agg_prix_m2_mensuel, qui mesure la dispersion justifiant la fenêtre glissante,
et ref_seuils_dispersion, qui documente les seuils cités au
README. Déclarées comme telles, pas subies.
La règle de gouvernance écrite le 19 août — aucun agrégat publié sous cinq transactions 
— est devenue le 19 septembre un test qui échoue. C'est ce qui sépare une charte d'une
gouvernance.

## 2026-09-21 - S6-J4 : Retirer le double
[OK    ] agg_prix_m2_evolution : identique
           31176 lignes, signature 288244322853056360201259
[OK    ] agg_prix_m2_glissant : identique
           31176 lignes, signature 288804239373805585030098
[OK    ] agg_prix_m2_mensuel : identique
           12669 lignes, signature 117768913773059727173619
[OK    ] dim_commune : identique
           34875 lignes, signature 320664432050200447135258
[OK    ] mart_prix_m2_reference : identique
           11383 lignes, signature 104679694271579681982287
[OK    ] ref_seuils_dispersion : identique
           2 lignes, signature 14465713426908130606
[OK    ] ref_seuils_prix_m2 : identique
           1 lignes, signature 3532740642176759688
[OK    ] stg_mutations : identique
           66151 lignes, signature 611580110470407949607166
[OK    ] stg_mutations_filtrees : identique
           46655 lignes, signature 432926588442370536393567
- 21/09 : chaîne Python de transformation supprimée après quatre semaines de fonctionnement en parallèle. 
  9 relations sur 9 prouvées identiques avant suppression. Signature du mart inchangée.
- Le test de clone a révélé que build.py lisait dbt.mart_prix_m2_reference avant que dbt ne l'ait créé.
  Invisible en local, où la table subsistait d'une exécution précédente.
- Trois tests de données portés sous dbt, harnais Python supprimé. Compteur dbt de 41 à 44.
- Un contrôle temporaire qui devient permanent devient du bruit. comparer sort du rituel demain.

## 2026-09-22 - S6-J5 : L'hygiène, par le contrôle et non par la vigilance
[ECHEC ] signature illisible
           Traceback (most recent call last):  File "<string>", line 1, in <module>_duckdb.CatalogException: Catalog Error: Table with name "dbt.mart_prix_m2_reference" does not exist because schema "dbt" does not exist.System.Management.Automation.RemoteExceptionLINE 1: SELECT count(*), sum(hash(t)) FROM dbt.mart_prix_m2_reference t

## 2026-09-23 - S6-J6 : Contrôle S6 et bascule vers le montrable
Point de contrôle S6 :
Critère | Etat | Date
ref_seuils_prix_m2 rend dix fois la même signature | atteint | 18/09
Chaîne complète sous dbt - 10 modèles | atteint | 19/09
Le mart retrouve 104679694271579681982287 | atteint | 19/09
9 relations sur 9 identiques avant suppression | atteint | 21/09
SQL de transformation retiré de sql/, commit isolé | atteint - 404 lignes supprimés, 0 ajoutée | 21/09
Harnais Python supprimé, 3 tests portés | atteint 41 -> 44 | 21/09
Les quatre constats de la S5 soldés par un contrôle | 3 sur 4 | 22/09

Le critère de la semaine disait « soldés par un contrôle, non par un correctif ponctuel ». Deux constats sur quatre ne le sont qu'à moitié.

Constats ouverts, à lister par la suite :
 - J1 et J2 inversés par rapport au plan : le déterminisme, qui devait bloquer le reste, est passé second. Aucune conséquence, parce que 'comparer()'
 rendait déjà 'ref_seuils_prix_m2' identique dans une même session.
 - Versions non épinglées : dbt 1.12.3 -> 1.12.5 en trois semaines, divergence observée entre deux machines différentes.
 - 'collateral.build' ne construit plus rien depuis le 21/09 : il charge. Son nom ment.
 - 'stg_mutations_filtrees' dépend d'un modèle 'int_' : convention dbt inversée, dette de nommage du 11/09.
 - Trois défauts inventoriés le 17/09 toujours présents : le CAST implicite et la sous-requête scalaire du glissant, le seuil 5 en dur dans le mart.
 Les trois autres sont soldées ou inexistants. 

Découlement S7 et S8 :
 - S7 - le premier écran : README réorganisé autour des trois questions, le reste renvoyé vers 'docs/'. Le nom 'collateral.build' corrigé.
 Le seuil 5 en '{{ var() }}'
 - S8 - la preuve durable : versions épinglées, 'requirements.txt' soldé, publication de la documentation par GitHub Actions

## 2026-09-26 - S7-J1 : Le premier écran
 	    Q1	Q2	    Q3	    Bonnes réponses sur le premier écran
Avant	oui	absente	fausse	1 sur 3
Après	oui	oui	    oui	    3 sur 3

Un motif de recherche testé sur un positif connu a révélé six lignes qu'il avait manquées. Un contrôle qui ne trouve rien n'a rien prouvé tant qu'on ne l'a pas vu trouver quelque chose.

## 2026-09-28 - S7-J2 : Les noms qui mentent
"git mv" indexe immédiatement. Un "git add -A" suivant l'embarque dans le commit d'à côté, dont le message ne le dit pas. Et un test de clone lancé sans "-Branche" vérifie "main", pas ce qu'on vient de changer.

## 2026-09-29 - S7-J3 : Solder les deux constats à moitié
Trois echécs, une cause. "dbt build" en code 2 - projet illisible - a entraîné le compteur et la signature.
Le rituel présente les conséquences au même niveau que la cause ; il faut lire le premier échec dans l'ordre d'exécution.

## 2026-09-30 - S7-J4 : Le test du tiers
Point de contrôle S7
Critère | Etat | Date
Le test du tiers a eu lieu, chronométré avant et après | avant : 1 réponse juste sur 3 au premier écran, mesure de l'auteur. Après : 3 sur 3 au premier écran. | 26/09 - 30/09
Les noms disent ce que font les objets | "collateral.load", "int_mutations_filtrees", "seuil_publication" en variable | 28/09 - 29/09
Les deux constats S5 soldés par des contrôles vus en rouge | liste blanche de la racine, fonctions instables - S6 à 4 sur 4 | 29/09
Chaque séance terminée par une branche fusionnée | J1, J2 et J3 oui, J4 ce soir | -
Constats de la semaine :
 - Le README mentait à quatre endroits - le fichier le plus lu, le seul qu'aucun contrôle ne surveillait.
 - Un motif de recherche avait manqué six lignes, révélées par un test sur un positif connu.
 - 'verif_clone' lancé sans '-Branche' a testé l'ancien 'main' : un contrôle vert qui regardait ailleurs.
 - Un renommage a retiré neuf tests en silence, attrapé par le compteur du 22/09. Un doublon YAML, lui, à été bruyant.
 - 'sql/analyses' cassé depuis le 21/09, découvert huit jours plus tard.
 - Le catalogue publié avait deux semaines de retard - republié aujourd'hui, à la main.
Constats ouverts, reportés :
 - versions non épinglées, 'requirements.txt' à solder
 - publication manuelle du catalogue - le retard découvert ce matin en est la démonstration
 - les commandes du README ne sont pas celles qu'exécute 'verif_clone'
 - le rituel présente une cascade comme trois échecs
 - 'sql/analyses/' vers le dossier 'analyses/' de dbt
 - le chiffre du premier écran, à mettre à jour à la livraison DVF d'octobre.

## 2026-10-01 - S8-J1 : Trois réponses écrites, puis les versions
DVF - consultation du 01/10/2026 a 09h00
 - page DVF geolocalises, dernière mise à jour affichée : https://www.data.gouv.fr/datasets/demandes-de-valeurs-foncieres-geolocalisees
 - fichiers geo-dvf/latest/csv : https://files.data.gouv.fr/geo-dvf/latest/csv/2025/departements/, date des fichiers: 2026-05-18
 - livraison d'octobre : non publiée
Une installation sans verrou aurait pris 13 versions transitives différentes de celles de ma machine, dont le parseur de dbt. Mesuré le jour même où j'ai décidé de les figer.

## 2026-10-02 - S8-J2 : Un README qui ne peut plus mentir
Mensonge du 26/09 | Attrapé ?
"pip install -r requirements.txt", "python src/build.py" | oui - commandes du bloc, différentes du fichier exécuté
"python -m collateral.tests_donnees" | oui - même raison
"pytest # 16 tests unitaires" | à moitié - la commande, oui ; le nombre, non
"dbt introduit en semaine 10" | non - de la prose, hors du bloc
Ce contrôle prouve la cohérence, pas la vérité. Si le fichier et le README disent la même chose fausse, il passe. C'est "verif_clone", en exécutant le fichier, qui en prouve la justesse.
Tout ce qui est en prose lui échappe : les dates, les comptes comme "44 tests au 26/09", le chiffre de Rouen qui veillera à la livraison DVF.

## 2026-10-03 - S8-J3 : Chaque fusion reconstruit tout
Première exécution de `lancer.txt`sous Linux, verte du premier coup de construction. Chaîne complète en 58s, catalogue republié automatiquement, date de génération vérifiable par URL.
Les deux actions de l'exemple officiel GitHub étaient dépréciées. Ce sont les annotations de la CI qui l'ont signalé, pas la documentation.
`gh-pages`supprimée : plus aucune publication de dépend d'un geste manuel.

## 2026-10-05 - S8-J4 : Le vrai tiers, et la livraison comme événement
Premier retour de pair : un collègue a lu le README en 4 min 15 et répondu aux trois questions. Sa seule erreur, confondre les deux scripts de vérification, est un écart qu'aucun auteur ne peut voir.
La version des sources est déclarée. Une empreinte différente fait échouer le téléchargement, y compris sur un fichier déjà présent — vu en rouge.
La CI de la PR a confirmé la déclaration sur un téléchargement neuf sous Linux. La prochaine livraison DVF sera un échec explicite, pas une divergence silencieuse.
Le test en rouge a d'abord attrapé une vérification non branchée : altérée, l'empreinte passait. Sans ce test, la journée pouvait se clore sur un contrôle que rien n'appelait.

## 2026-10-07 - S8-J6 : La démonstration, et le contrôle S8
Point de contrôle S8 :
Un clone installe exactement les versions épinglées - tenu, 01/10. `constraints.txt` ; `verif_clone.ps1` affiche `dbt=1.12.4`.
Chaque fusion reconstruit la chaîne sous Linux et republie le catalogue - tenu, 03/10. Runs n°3, 4 et 7 ; `generated_at`.
La CI exécute les commandes mêmes du README - tenu, 03/10. `bash -ex scripts/lancer.txt`, contrôlé contre le README depuis le 02/10.
Une nouvelle livraison DVF devient un échec explicite - tenu, 05/10. Vu en rouge sur un fichier déjà présent ; confirmé par la CI de la PR sur un téléchargement neuf.
Un collègue a lu le README - tenu, 05/10. 4 min 15, trois réponses, une erreur de nom de script.
La démonstration répétée deux fois, chronométrée - aujourd'hui, 6min et 4min50.
Les constats ouverts :
La signature n'est pas comparée en CI - décision du 06/10 de ne pas toucher `publication.yml`.
La définition de la signature est peut-être dupliquée entre `verif_depot` et `verif_clone`.
`Etape` ne détecte pas les erreurs PowerShell, seulement le codes retour des programmes externes (02/10).
La ligne de versions de `verif_clone` n'est pas comparée à `constraints.txt`.
Les noms `verif_depot` et `verif_clone` se confondent - relevé le 05/10.
La procédure de publication manuelle du 15/09, à dater comme historique ; la cause de la première tentative du run n°3.
La cascade du rituel, `sql/analyses/`, le chiffre du premier écran à la livraison d'octobre.

## 2026-10-08 - S9-J1 : Deux demandes, puis une CI qui juge le code
Constats :
N° | Constat | Statut | Raison
1 | Signature non comparée en CI | accepté | Décision du 06/10. Le récit et la fiche disent "reconstruite et testée sous Linux", pas "même résultat".
2 | Définition de la signature dupliquée | reporté au 15/10 | Ce n'est plus un "peut-être" : il existe trois définitions actives, identiques au 08/10. `controle.signature()` (`src/collateral/controle.py`, l. 33), `verif_depot.ps1` l. 305 et `verif_clone.ps1` l. 175. Les deux scripts n'appellent pas la fonction qui existe déjà : ils devront l'appeler.
3 | `Etape` ne voit pas les erreurs PowerShell | accepté | La garde `Test-Path $dbt` du 02/10 couvre le seul cas rencontré. Le cas général reste une issue.
4 | Versions de `verif_clone` non comparées à `constraints.txt` | accepté | L'installation se fait déjà sous `-c constraints.txt`. La ligne affichée n'est qu'une information, pas une garantie.
5 | `verif_depot` et `verif_clone` confondus | reporté au 22/10 | C'est le seul constat venu d'un tiers. Un renommage touche le README et les deux scripts : il a sa place dans la semaine de mise en présentation.
6 | Publication manuelle du 15/09 à dater | soldé aujourd'hui | ligne datée du 03/10 ajoutée à `docs/gouvernance.md` (d5c936a)
7 | Cause de la 1ere tentative du run n°3 | soldé | Aucun échec : la première tentative est verte, c'était une relance manuelle.

CI qualité distincte de la construction : lint, format et 31 tests unitaires à chaque PR, verdict en ~25s. Vue en rouge sur la PR n°48 (format) pendant que la construction restait verte : chaque workflow a son verdict.
Publication externe non visée ; positionnement 2027 traité à l'EAEC. Deux badges verts en tête du README.
Deux pushes directs sur `main` dans la même matinée : règle sur `main` (PR et vérification qualité obligatoires), prouvée le jour même par un push refusé (GH013).

## 2026-10-09 - S9-J2 : Kimball avant le code
Conception de l'étoile écrite avant toute ligne de SQL : grain = une mutation retenue, trois dimensions, inventaire des 20 colonnes.
Dimension temps au jour, décidée sur le SQL des marts : aucun mart ne lit le jour, tous ont besoin d'un calendrier mensuel complet, garanti aujourd'hui par les données, demain par construction.
Type de bien : dimension. Première PR sous la règle du 08/10 : la vérification qualité y est marquée "Required".

## 2026-10-10 - S9-J3 : l'étoile
Rangé dans marts/, dim_commune lit source() directement, alors que la convention dbt réserve les sources à la couche staging.
fait : 13 modèles et 58 tests, PASS=68 WARN=3 ; cardinalité vue en rouge ; dim_temps sans trou sur 1 095 jours ; mensuel identique à l’étalon avant, 10/10, prouvé après fusion entre 11h15 et 11h18 ; catalogue publié avec l’étoile. motif du rituel vu en rouge sur `FROM dbt.fct_mutations`
constat : dbt.stg_mutations_filtrees, orphelin du 29/09 au 10/10, supprimé. Contrôle candidat : comparer les tables du schéma dbt au manifeste. Statut à poser au J6.
coincé : deux écarts à l’attendu passés sans arrêt (voir ci-dessous).
Le plan annonçait exactement six lignes dans git status. Il y en avait sept, à cause de JOURNAL.md, et le git add -A a quand même suivi : la ligne du journal est partie dans le commit des modèles.
Sans conséquence ici, mais c’est le même scénario que les 11 tables au lieu de 10 ce matin.
La règle 13 ne consiste pas à lancer git status, mais à le lire en le comparant à ce qu’on attend.

## 2026-10-12 - S9-J4 : les marts lisent l'étoile
fait : branche `feat/etoile-marts`. Tous les marts lisent l’étoile. Le glissant lit `fct_mutations` et `dim_temps`, et la comparaison donne 10/10 avec les signatures attendues (glissant, évolution, mart). `int_mutations_filtrees` n’a plus qu’un enfant. dbt ls ne rend que 2 lignes. L’étoile est dans le catalogue en ligne. La comparaison est devenue une commande avant sa troisième exécution. Les trois listes sont devenues des `relationships` : toujours 58 tests, tous verts. Le schéma `avant` est supprimé
constat : aucune exécution `schedule` entre la n°32 (samedi, 11:20) et la n°33 (ce matin). Le déclencheur est pourtant correct : `cron: "17 6 * * 1"` est sur `main` depuis le 08/10. La documentation GitHub le prévoit : une exécution planifiée peut être abandonnée quand la plateforme est surchargée. La détection de la livraison DVF n’a pas manqué pour autant. L’exécution n°34 de 11:12 a retéléchargé les sources et validé leurs empreintes : la livraison d’octobre n’était pas encore publiée à cette heure-là. Revérifier lundi 19/10 à 8h17.
coincé : RAS
`int_mutations_filtrees` calcule encore `mois`, `annee` et `trimestre`, alors qu'aucun modèle ne les lit plus depuis le rebranchement du glissant. Les retirer changerait sa structure et sa signature : statut à poser au J6, pas aujourd'hui.

## 2026-10-13 - S9-J5 : accélération A, l'histoire de Le Héron
"Go : J1 à J4 validés"
fait : branches `feat/cog-2024` et `feat/snapshot-cog`. Lecture page dbt sur les snapshots, récupérer millesime antérieur à la fusion et déclarer son empreinte, snapshot du COG brut, test singulier qui consomme le snapshot et prouve la transition, nouveau compteur dans rituel.
constat : le contrôle des tables orphelines devra compter les snapshots : `snap_cog_communes` n'est pas un modèle et apparaîtrait comme orpheline. Le contrôle DVF supprimé et le test ajusté à tort.
coincé : RAS
temps passé : 1h45

## 2026-10-14 - S9-J6 : défendre l'étoile, et le contrôle S9
Faits :
Critère | Etat | Date
Chaque PR lance lint, tests unitaires et `dbt build` sous Linux, avec les badges au README | tenu | 08/10. La qualité a été vue en rouge sur la PR n°48 ; la construction tourne sur chaque PR depuis le 03/10. Etat du badge construction le 14/10 : vert, exécution n°46, puis publication de 15:58 après la PR n°62.
Un modèle en étoile alimente les marts, signature inchangée | tenu | 12/10. `int_mutations_filtrees+1` ne rend que 2 lignes ; 10/10 identiques à l'étalon ; 11383 cellules, `104679694271579681982287`
Le choix de chaque dimension est écrit et justifiable à l'oral | écrit le 09/10 et mis à l'état réel le 12/10 | oral aujourd'hui, 1min puis 1min40
Accélération A, le snapshot | tenu | 13/10. La fusion est capturée de 2024 à 2026 ; le test est vert en local et en CI (catalogue de 16:58 avec le snapshot) ; 1h45 pour 1h30.
Constats S9 :
Constat | Date | Statut | Raison ou suite
`dim_commune` lit `source()` depuis marts/ | 10/10 | accepté | Sa forme définitive viendra avec l'historique (SCD2). Un `stg_` ajouté aujourd'hui serait à refaire.
Orphelin `stg_mutations_filtrees` | 10/10 | soldé le 10/10 | Supprimé.
Contrôle candidat : tables du schéma `dbt` contre le manifeste, snapshots compris | 10/10 | reporté en S10 | Avec l'incrémental, qui créera de nouvelles tables.
`mois`, `annee`, `trimestre` inertes dans `int_mutations_filtrees` | 12/10 | reporté en S10 | Sans effet sur le mart, mais un `not_null` de moins : graphe à `13 1 58`
Passage planifié absent | 12/10 | reporté au 19/10 | Revérification à 8 h 17.
La CI qualité ne lit pas le YAML dbt | 12/10 | reporté en S10 | Ajouter `dbt parse`, qui tourne sans données.
Contrôle DVF supprimé, test ajusté à tort | 13/10 | soldé le 13/10 | PR n°61
Deux écarts à l'attendu passés sans arrêt | 10/10 | soldé le 12/10 | Les `git status` annoncés tombent juste depuis le J4.
Glissant et évolution non documentés dans le catalogue | 12/10 | reporté en S11 | Semaine de mise en présentation.
Rejouer le passage 2024 corrompt l'historique du snapshot | 13/10 | accepté | La ligne est réservée aux bases neuves, le snapshot le dit, et le test "version à rebours" le détecte.
Publication non faite après la PR n°61 | 13/10 | soldé le 14/10 | Fausse alerte : catalogue lu en cache. L'exécution n°46, qui suit la PR n°61, était verte ; relu sans cache, le catalogue en ligne datait du 14/10 à 15:58 (`generated_at`).
`dim_type_bien` lue seulement par quatre tests `relationships` | 14/10 | accepté | Contrat du domaine : ses lecteurs sont les tests qui le font respecter. Aucun mart n'a besoin de la joindre tant que sa clé se suffit à elle-même.
`ordre_affichage` lue par rien | 14/10 | reporté au 20/10 | Supprimée au J5 avec les colonnes inertes : aucune couche d'affichage dans le projet, on l'ajoutera avec son consommateur. `docs/modelisation.md` l.43 la cite encore dans la raison de la dimension : à corriger dans le même commit.

## 2026-10-15 - S10-J1 : Solder, et une seule signature
fait : la dette soldée (PR n°63) ; le constat S8 n°2 soldé le 15/10 (PR n°64) ; arrêt à l’étape 3.3, fichier v_commune_2024.csv manquant (dev entre deux PCs entre les deux jours) ; la livraison DVF, toujours absente le 15/10 vers 20:05 : le clone neuf a retéléchargé les sources et les empreintes sont conformes ; 1h15
constat : Un environnement existant ne reçoit ni la nouvelle source ni le passage 2024 du snapshot | 15/10 | reporté en S11 | Sur cette machine, aucune exécution dbt entre le 12/10 et le 15/10 au soir : git pull a apporté les PR n°58 et 59, pas le fichier ni l’historique. load l’a signalé, puis transition_le_heron. Réparé le 15/10 : téléchargement, suppression du snapshot, passage 2024, rituel vert. Aucune donnée perdue. Le README ne décrit que le clone neuf : la mise à jour d’un environnement existant reste à écrire, avec le « que faire » que le test du snapshot ne donne pas. ; -Nettoyer supprime le WAL de la base légitime | 15/10 | reporté au 19/10 | Le filtre des bases égarées n’exclut que collateral.duckdb. Un WAL laissé par une session interrompue contient des écritures validées : le supprimer les perd, et l’historique du snapshot ne se reconstruit pas par dbt build. D’ici là, rituel sans -Nettoyer.
la PR n°64 a été fusionnée à 20:04, avant le verdict du clone neuf et avant le rouge.

## 2026-10-16 - S10-J2 : Parser à chaque PR, concevoir l'incrémental
fait : PR n°66, dbt parse dans la vérification qualité : vu en rouge sur un ref() vers un modèle inexistant (étape « Projet dbt », 31 s, code 2, fusion bloquée), annulé, fusionné à 08:30 ; livraison : page du jeu géolocalisé consultée à 08:31, la mise à jour du 16/10 porte sur la documentation, fichiers servis datés du 18/05/2026, pas de livraison d’octobre ; PR n°67, docs/incremental.md, complété le jour même ; 56 min.
constat : `docs/architecture.md` mêle l'historique daté et des sections non datées devenues fausse | 16/10 | reporté en S11 | "Ce qui reste côté Python après bascule" cite `sql/01_raw_communes.sql`, qui n'existe plus ; "Ecarté d'ici le 10 octobre" a passé sa date et range encore les snapshots parmi les renoncements, alors que `snap_cog_communes` tourne depuis le 13/10 ; "Contrôle freshness" parle de `build.py`. Semaine de mise en présentation.
demain : les tables orphelines d'abord, puis le modèle incrémental, construit exactement comme le document le décrit.
Documentation dbt : quatre questions à résoudre par écrit :
Quelles stratégies `dbt-duckdb` accepte : `append`, `delete+insert`, `merge` (DuckDB 1.4.0 minimum), `microbatch` (dbt 1.9 minimum)
Quand `is_incremental()` est vrai : le modèle doit déjà être existant en tant que table dans la base de données, le flag `full-refresh` ne passe pas, le modèle exécuté est configuré avec `materialized='incremental'`
Ce que devient une ligne absente du nouveau lot : `append` et `merge` la gardent ; `delete+insert` la supprime seulement si sa clé figure dans le lot. Avec la clé `millesime`, une vente retirée d’un millésime relivré disparaît ; avec la clé `id_mutation`, elle reste.
Ce que fait `on_schema_change` par défaut : `on_schema_change='ignore'` une nouvelle colonne ajoutée n'est pas prise en compte, une colonne supprimée fait tomber `dbt run` en erreur.

## 2026-10-17 - S10-J3 : D'abord les tables orphelines, puis `stg_mutations` en incrémental
fait : PR n°69 (17/10), contrôle des relations orphelines : premier passage sans orpheline sur ce PC, vu en rouge sur `dbt.temoin_orpheline` ; PR n°70 (19/10), `stg_mutations` en `delete+insert` par millésime : un `--full-refresh` sur la base existante, signature du mart inchangée, seconde exécution sans fichier à retraiter, `on_schema_change` vu en rouge (colonne témoin) ; preuves datées dans `docs/incremental.md` ; 1h40 (17/10 et 19/10).
constat : Environnement existant, deux gestes de plus | 19/10 | reporté en S11 | Sur l'autre PC, après le `git pull` : un `dbt build --full-refresh --select stg_mutations+`, car la table existante ferait échouer la branche incrémentale, puis le premier passage du contrôle des orphelines. A écrire avec la procédure de mise à jour d'un environnement existant.

## 2026-10-19 - S10-J4 : le passage du lundi, puis la livraison simulée.
fait : passage planifié soldé, n°71 de construction-et-publication, déclenchée par `schedule`, verte, à 15:26 (13:26 UTC) sur `c7030cd` : empreintes conformes, pas de livraison d'octobre à cette heure-là ; PR n°71, corrections du J3 ; PR n°72, constat WAL du 15/10 soldé, vu sur un WAL vide factice ; PR n°73, `python -m collateral.simulation` : incrémental identique au full refresh, 13/13 et code 0, calibrage `merge` sur `id_mutation` 4/13 et code 1 ; 1h26.
constat : Le passage planifié est en retard, pas abandonné | 19/10 | soldé le 19/10, sans changement | Pour une cron à 06:17 UTC : n°37 le 12/10 à 17h35 (15:35 UTC), n°71 le 19/10 à 15:26 (13:26 UTC), sept à neuf heures de retard. Le constat du 12/10 concluait à un abandon : il a été écrit avant la n°37. La détection est hebdomadaire et ce retard ne la fait pas manquer : la cron reste. Un abandon ne se conclut qu'après la fin du lundi.
constat : Le commentaire de la cible `dev` de `transform/profiles.yml` est périmé depuis le 21/09 | 19/10 | reporté en S11 | "La chaîne Python et dbt coexistent", "bascule prévue au J5" : la chaîne Python a été supprimée le 21/09. Même passe que le constat `docs/architecture.md` du 16/10, qui y gagne deux erreurs de la section des dépendances figées : `--exclude-editabl`, `"".[dev]""`.

## 2026-10-20 - S10-J5 : les colonnes inertes, et le chapitre 1
fait : PR n°77, colonnes inertes retirées : `mois`, `annee`, `trimestre` d'`int_mutations_filtrees` (constat du 12/10 soldé) et `ordre_affichage` de `dim_type_bien` (constat du 14/10 soldé) ; aucun lecteur, prouvé avant suppression par `dbt ls` et `git grep` ; contre l'étalon `avant` : 12/14 identiques, les deux écarts sont les colonnes retirées, colonnes restantes de même signature ; mart `11383 104679694271579681982287` ; graphe `13 1 60` ; 21/10 midi, Reis & Housley ch. 1 lu en entier, trois lignes hors dépôt ; 2h10.
constat : `docs/modelisation.md` l. 25 annonce encore le snapshot comme traitement prévu | 20/10 | reporté en S11 | Le snapshot tourne depuis le 13/10, mais `dim_commune` lit toujours le COG 2026 : l'écart Le Héron reste toléré (WARN). Avec `sql/analyses/05_matrice_type_annee.sql` l. 13-14, où `volume_2024` et `volume_2025` comptent 2023 : trace morte, mais publique. Même passe que les constats du 16/10 et du 19/10.

## 2026-10-21 - S10-J6 : Le cycle de vie, et le contrôle S10
fait : point de contrôle et bilan horaire S10 ; S11 écrite ; livraison d'octobre toujours absente le 21/10 à 15:25 (construction n°85 verte, empreintes conformes) ; 24 min. Le soir : Reis & Housley ch. 2 lu jusqu'à « Data Management », docs/cycle-de-vie.md première version (cinq étapes et sécurité) ; 1h24.
Point de contrôle S10 :
Critère | Etat | Date
La signature n'est définie qu'à un endroit | tenu | 15/10. PR n°64 : `controle.signature()`, que `verif_depot` et `verif_clone` appellent par `--signature` ; trois appels, une valeur ; vu en rouge.
Chaque PR parse le projet dbt | tenu | 16/10. PR n°66 : `dbt parse` dans le job exigé `verification` ; vu en rouge sur un `ref()` vers un modèle inexistant, fusion bloquée.
Une table orpheline fait échouer le rituel | tenu | 17/10. PR n°69 : toute relation de la base doit figurer au manifeste, sources comprises ; vu en rouge sur `dbt.temoin_orpheline`.
Les colonnes inertes ont disparu, signature du mart inchangée | tenu | 20/10. PR n°77 : 12/14 identiques à l'étalon `avant`, les deux écarts sont les colonnes retirées ; `11383 104679694271579681982287` ; graphe `13 1 60`.
L'incrémental rend exactement le full refresh, vu en rouge sur une stratégie naïve | prouvé sur livraison simulée le 19/10, en attente de la livraison réelle | 19/10. PR n°70 et 73 ; `delete+insert` par millésime ; `python -m collateral.simulation` 13/13, code 0 ; `merge` sur `id_mutation` 4/13, code 1.
Reis & Housley ch. 1 et 2 lus, collateral-lab situé dans le cycle de vie | partiel | 21/10. Ch. 1 le 21/10 à midi ; ch. 2 jusqu'à « Data Management », la suite en tête de la S11 ; docs/cycle-de-vie.md, première version : cinq étapes et sécurité.
Les deux dates fixes | tenues | 15/10 : constat S8 n°2 soldé (PR n°64). 19/10 : passage planifié soldé, n°71 verte, en retard et non abandonné.
Constats en fin de S10 :
Constat | Date | Statut | Suite
Environnement existant : nouvelle source, passage 2024, `--full-refresh` de `stg_mutations`, premier passage des orphelines | 15/10 et 19/10 | reporté en S11 | Procédure de mise à jour au README ; à appliquer sur l'autre PC.
`docs/architecture.md` en partie périmé, avec `--exclude-editabl` et `"".[dev]""` | 16/10 et 19/10 | reporté en S11 | Semaine de mise en présentation.
Commentaire de la cible `dev` de `profiles.yml` | 19/10 | reporté en S11 | Même passe.
`docs/modelisation.md` l. 25 et `sql/analyses/05` l. 13-14 | 20/10 | reporté en S11 | Même passe.
Glissant et évolution non documentés au catalogue | 12/10 | reporté en S11 | Même passe.
Noms `verif_depot` et `verif_clone` | 05/10 | reporté au 22/10 | Seul constat venu d'un tiers.
Seuils p1/p99 par millésime | 16/10 | en attente de la livraison réelle | Propre PR, nouvel étalon daté (`docs/incremental.md`).
Livraison DVF d'octobre | 12/08 | en attente | Absente le 21/10 à 15:25 (construction n°85 verte) ; détection chaque lundi, avec plusieurs heures de retard.
Acceptés, inchangés : signature non comparée en CI (S8 n°1), `Etape` et les erreurs PowerShell, versions de `verif_clone`, `dim_commune` lit `source()` depuis marts/, rejouer le passage 2024, `dim_type_bien` lue par quatre tests.

## 2026-10-22 - S11-J1 : Solder, puis deux noms qui se distinguent
fait : Reis & Housley ch. 2, Data Management lu ; PC perso remis à niveau, base neuve par les commandes du README, signature `11383 104679694271579681982287`, rituel vert ; PR n°83, dette S10 soldée ; PR n°84, `verif_depot` → `etat_depot` et `verif_clone` → `reproduction_clone_neuf` (constat S8 n°5 soldé le 22/10) : anciens noms seulement au journal, les deux contrôles verts sous leurs nouveaux noms ; 58min.
constat : Environnement existant, deux gestes de plus | 19/10 | appliqué le 22/10 sur l'autre PC, procédure au README le 23/10 | Base du 17/10 à 08:18, sans WAL ; orphelines au premier passage : aucune ; `dbt build --select stg_mutations` sur l'ancienne base : Binder Error, `empreinte_source` introuvable dans la table existante ; remise à niveau par une base neuve (commandes du README), PASS=71 WARN=3, signature retrouvée.

## 2026-10-23 - S11-J2 : La fin du chapitre 2, et ce qui est périmé
fait : Reis & Housley ch. 2 lu en entier ; PR n°86, `docs/cycle-de-vie.md` : dette du 22/10 soldée (trois raisons d'étapes encore des définitions, remplacées le 23/10), puis les six courants, chacun avec une raison ; PR n°87, péremption : `docs/architecture.md` (neuf sections corrigées ou datées, dont `--exclude-editable` et `".[dev]"`), commentaire de la cible dev, `docs/modelisation.md` l. 25, `sql/analyses/05` annoté ; README : bloc Lancer rendu en code (paragraphe depuis le 02/10), 60 tests, procédure de mise à jour d'un environnement existant ; nouveaux noms des scripts distingués par un tiers (réponse du 22/10/2026) ; 1h09.

## 2026-10-24 - S11-J3 : Une source qu'on ne contrôle pas
fait : PR n°90, protocole de validation externe : tolérance ±10 %, trois cellules et fenêtre déclarées, commit de 16:41 poussé avant toute lecture des notaires (PR fusionnée à 16:54) ; PR n°93 (25/10), comparaison au dossier de presse 2025 des notaires (base Perval, ventes du 01/07/2024 au 30/06/2025, fenêtre du projet à fin juin 2025) : 2 sur 2 cellules comparables dans la tolérance (Rouen, appartements -0,0 % ; Le Havre, appartements +1,8 %), Le Havre maisons non publié par la source ; corrections du J2 : PR n°89, 12 min ; Reis & Housley ch. 3, *What Is Data Architecture?* et *Principles of Good Data Architecture* : lus le 24/10 ; 1h23.
constat : Le commentaire de `mart_prix_m2_reference.sql` (l. 11-12) dit le seuil de publication « en dur », alors qu'il est en `var('seuil_publication')` depuis le 28/09 | 24/10 | soldé le 28/10 (PR n°102) | À corriger avec le catalogue, même famille : la documentation des marts.
constat : Une comparaison vide fusionnée sous le nom « comparaison et résultat » (PR n°91) | 24/10 | soldé le 25/10 (PR n°93) | Tableaux sans ligne, README inchangé. Un commit se relit avant d'être nommé : `git diff --staged` avant chaque `git commit`.
constat : Les deux gabarits du J3 publiés avec leurs chevrons par le commit du journal (PR n°92), la phrase au README et la ligne « fait » au journal | 24/10 | soldé le 28/10 | Journal corrigé le 25/10, README non : `git diff --staged` affichait la ligne, la relecture ne l'a pas vue. `etat_depot` échoue désormais sur un gabarit non rempli (règle 12).

## 2026-10-26 - S11-J4 : L'architecture, en entier
fait : corrections du J3 : PR n°94, 5min ; PR n°95, dette : `docs/robustesse.md` daté comme historique ; Reis & Housley ch. 3, de *Major Architecture Concepts* à la fin : lu ; PR n°96, `docs/architecture.md` : section des principes publiée incomplète (deux gabarits, principe 1 en « x », principes 6 et 8 inexacts) ; 1h31.
constat : `docs/robustesse.md`, lié au README sous « Fiabilité », présentait comme actuel l'état d'avant le 01/09 | 26/10 | daté le 26/10, réécriture à décider au point de contrôle S11 | Manqué par la péremption du J2. Son tableau ne s'affiche pas en tableau : la ligne de séparation manque.
constat : Le contrôle des gabarits, annoncé au J3 puis au J4, absent de `main` : le fichier copié depuis Téléchargements était identique à celui du dépôt | 26/10 | soldé le 28/10 | Diff vide, aucun échec, puis « nothing to commit » : trois attendus manqués, et la séance a continué. Un attendu écrit en commentaire ne contrôle rien : les blocs portent désormais une garde qui arrête tout.
constat : Section des principes fusionnée avec deux gabarits et un principe en « x » (PR n°96) | 26/10 | soldé le 28/10 | Le contrôle l'aurait arrêtée s'il avait été installé. Une section inachevée glisse, ou se publie comme inachevée : jamais avec des « x ».

## 2026-10-27 - S11-J5 : Choisir une technologie
fait : corrections du J4 : PR n°98 (28/10), 7min (contrôle des gabarits en échec sur `docs/architecture.md:18`, puis vert ; principes et journal corrigés) ; construction de la PR : verte, empreintes conformes ; Reis & Housley ch. 4, jusqu'à *Serverless Versus Servers* : lu ; critères du chapitre relevés au brouillon, les trois choix restent à relire un par un ; 1h30.

## 2026-10-28 - S11-J6 : Le catalogue, et le contrôle S11
fait : corrections du J5 : PR n°100, 15min ; Reis & Housley ch. 4, de *Serverless Versus Servers* à la fin : lu ; PR n°101, `docs/architecture.md` : choix technologiques ; PR n°102, glissant et évolution au catalogue, commentaire du mart corrigé, rituel complet vert (graphe `13 1 60`, signature `11383 104679694271579681982287`), catalogue publié vérifié (`generated_at` 2026-10-28T20:43:50.594868Z) — corrigé le 29/10 : ce `generated_at` précède la fusion de la PR n°102 (20:58 UTC), la vérification ne prouvait rien ; point de contrôle et bilan horaire S11 ; 1h30.
Point de contrôle S11 :
Critère | Etat | Date
Dette d'ouverture soldée avant tout ajout | tenu | 23/10. PR n°83 le 22/10 ; trois raisons d'étapes encore des définitions, remplacées le 23/10 avant les six courants (PR n°86).
Un tiers distingue les deux scripts à leur nom | tenu | 22/10. PR n°84 : `etat_depot` et `reproduction_clone_neuf`, anciens noms seulement au journal.
`docs/cycle-de-vie.md` couvre les six courants, avec des raisons | tenu | 23/10. PR n°86, corrections en PR n°89.
Plus aucun document actuel ne décrit un état passé | tenu, avec réserve | 28/10. PR n°87 le 23/10 ; manqués puis corrigés : `docs/robustesse.md` daté comme historique (PR n°95), l'aide d'`etat_depot` (PR n°98), le commentaire du mart (PR n°102). Réserve : `docs/robustesse.md` n'est plus faux, mais historique, et toujours lié sous « Fiabilité ».
Tolérance commitée avant la comparaison aux notaires, résultat publié tel quel | tenu | 24/10 et 25/10. Commit de 16:41, PR n°90 ; PR n°93 : 2 sur 2 cellules comparables dans ±10 % (Rouen, appartements -0,0 % ; Le Havre, appartements +1,8 %), Le Havre maisons non publié par la source. Phrase-gabarit restée au README du 24/10 au 26/10 (PR n°94).
Glissant et évolution documentés au catalogue | partiel (« tenu » le 28/10) | 28/10. PR n°102, catalogue publié vérifié par `generated_at`. Corrigé le 29/10 : cinq descriptions de colonnes étaient des consignes recopiées, et ce `generated_at` précédait la fusion ; repris au S12-J1.
Reis & Housley ch. 2 à 4 lus | tenu | 28/10. Ch. 2 les 22 et 23/10, ch. 3 les 24 et 26/10, ch. 4 les 27 et 28/10 : environ 100 pages.
Constats en fin de S11 :
Constat | Date | Statut | Suite
Constats reportés de la S10 : environnement existant, péremption, noms des scripts | 05/10 à 20/10 | soldés les 22 et 23/10 (PR n°84 et 87) | —
Gabarits non remplis publiés | 24/10 | soldé le 28/10 (PR n°98) | `etat_depot` échoue sur tout chevron restant ; les blocs portent des gardes.
Commentaire du mart : seuil dit « en dur » | 24/10 | soldé le 28/10 (PR n°102) | —
`int_mutations_perimetre` et `ref_seuils_dispersion` sans entrée au catalogue | 28/10 | reporté | Même famille que le glissant.
`docs/robustesse.md`, réécriture | 26/10 | reporté après l'EAEC | Avec un tableau qui s'affiche (ligne de séparation).
Simulation d'incrémental en CI | 21/10 | glissée | À placer par la S12 ; la CI ne parcourt toujours pas la branche `is_incremental()`.
Seuils p1/p99 par millésime | 16/10 | en attente de la livraison réelle | Propre PR, nouvel étalon daté (`docs/incremental.md`).
Livraison DVF d'octobre | 12/08 | en attente | Absente le 28/10 (construction de la PR n°98 verte, empreintes conformes) ; data.gouv annonce une mise à jour du jeu le 26/10, sans effet sur les fichiers du 76.
Constats acceptés : signature non comparée en CI, `Etape` et erreurs PowerShell, versions de `reproduction_clone_neuf`, `dim_commune` lit `source()` depuis `marts/`, rejouer le passage 2024, `dim_type_bien` lue par quatre tests | S8 à S10 | acceptés | Inchangés.

## 2026-10-29 - S12-J1 : Solder, puis 13 modèles sur 13
fait : dette S11 soldée avant tout ajout — PR n°104, publiée à 2026-10-29 10:30:12 UTC selon la garde (corrigé le 30/10 : c'est l'heure de la fusion, pas celle de la publication, qui n'a pas été notée) : journal du J6 annoté (numéros de PR, vérification du catalogue corrigée et datée, ligne « catalogue » du point de contrôle en partiel, constat du J3 soldé), bilan horaire S11, cinq descriptions du glissant et de l'évolution réécrites, `quantile_cont`, choix technologiques avec un critère du ch. 4 et un fait par ligne, garde de publication `scripts/verifier_publication.ps1` vue en échec sur le cas du 28/10 (code 1) avant d'être crue ; Reis & Housley ch. 5, de *Sources of Data* à *Types of Time* : lu ; PR n°105, catalogue : 13 modèles sur 13, comptés par une commande (11 sur 13 avant, code 1), publiée à 2026-10-29 20:00:12 UTC selon la garde (corrigé le 30/10 : ni une heure UTC, ni une heure de publication — fusion à 19:00:05 UTC, journal commité à 19:01:28 UTC ; publication postérieure confirmée par la garde le 30/10, heure de publication non relevée) ; 1h15.
constat : `ref_seuils_dispersion.sql` dit documenter les seuils « cites dans la section fiabilite du README » ; le README ne parle plus de dispersion depuis le 26/09 (commit 87d59da) | 29/10 | soldé le 05/11 | Garder ou retirer, à trancher en S13 : la raison de la décision du 19/09 est tombée ; le commentaire se corrige avec la décision. Retiré le 05/11 (PR n°115), signature inchangée.
constat : Les espaces multiples à l'intérieur d'une ligne n'ont pas survécu au collage du bloc de la garde : trois chaînes d'affichage de `scripts/verifier_publication.ps1` réduites à un espace (PR n°104), sans effet sur son comportement ; aucun autre fichier touché, comparés aux blocs testés | 29/10 | soldé le 30/10 | Alignement rétabli par des formats (`{0,-6}`, `{1,-21}`) ; les blocs n'ont plus d'espaces multiples dans une ligne.

## 2026-10-30 - S12-J2 : Ce que l'examen demande
fait : corrections du J1 : PR n°107, 10min ; Reis & Housley ch.5, *Source System Practical Details* : lu (p. 282 à 307) ; page officielle de l'examen relue le 30/10 à 11h10 : aucun écart avec le 28/10 ; sept domaines confrontés au projet, au brouillon : 5 pratiqués mais dans un état partiel, 2 jamais pratiqués ; 1h09

## 2026-10-31 - S12-J3 : Trancher, puis refermer une fuite
fait : corrections du J1 et du J2 : heure de publication du J1 non relevée, heure de consultation du J2 (11:10) ; Reis & Housley ch. 5, de *Whom You'll Work With* à la fin : lu (p. 307 à 320) ; PR n°109, ligne Génération relue avec le chapitre ; PR n°110, `evolution_pct` seulement sur une fenêtre N-1 complète et au-dessus du seuil : test singulier en échec sur 5508 cellules, zéro après la correction, évolutions publiées de 10393 à 4885, 11 383 cellules avant comme après, nouvel étalon `104651625292808720823545`, graphe `13 1 61` ; 52minutes.
Décision sur la certification, 31/10 à 13:00 :
Critère | Constat | Pèse vers
Ce que l'examen prouverait que le dépôt public ne prouve pas | maitriser le développement et la gestion d'un projet dbt de bout en bout (identification des sources, ingestion des données, définitions de modèles et tests, gouvernance de la donnée, débogage) | go
Couverture des sept domaines | 5 partiels, 2 jamais pratiqués (gouvernance, état), 7 sur 10 aux questions d'exemple (30/10) | go
Coût | 200 $ ; 5h de préparation sous le plafond de 10 h ; une place dans la file des cours (règle 1) | go
Calendrier | six mois de dbt le 03/03/2027 ; examen en 1.11, projet en 1.12.4, dbt Core 2.0 annoncé ; titre valable deux ans | go
Décision : go, pour 03/2027.
Ce qui la ferait changer : un programme qui change avant la date visée (version, domaines), ou une préparation qui ne tient pas sous le plafond de 10 h ; le financement ne change que qui paie.

## 2026-11-02 - S12-J4 : Hors dépôt
fait : hors dépôt, 30 min.

## 2026-11-03 - S12-J5 : Hors dépôt
fait : hors dépôt, 25 min.

## 2026-11-04 - S12-J6 : L'oral, puis clore le palier 1
fait : corrections du J3 : PR n°112, 17min, et deux fautes de l'entrée du J3 corrigées ici ; oral du critère du 12/08, chronométré : résultat au bilan du palier 1 ; passage planifié du 02/11 relu dans l'historique ; point de contrôle et bilan horaire S12 ; bilan du palier 1 ; S13 écrite ; 40min.
Point de contrôle S12 :
Critère | Etat | Date
Dette d'ouverture soldée avant tout ajout | tenu | 29/10. PR n°104, fusionnée avant le catalogue (PR n°105).
Publication vérifiée par une garde vue en rouge sur le cas du 28/10 | tenu | 29/10. Code 1 avant d'être crue (PR n°104) ; heures du J1 mal relevées, annotées le 30/10 (PR n°107).
13 modèles sur 13 au catalogue | tenu | 29/10. PR n°105, comptés par une commande (11 sur 13 avant).
Ch. 5 lu en entier, ligne Génération relue avec lui | tenu | 31/10. P. 266 à 320 en trois séances ; PR n°109, une phrase corrigée le jour même (PR n°112).
Décision go / no-go datée, ses critères avec elle, rien d'extérieur au projet | tenu après correction | 31/10. PR n°111 ; une phrase hors projet retirée le jour même (PR n°112).
Défaut d'`evolution_pct` compté en rouge, signature déplacée pour lui seul | tenu | 31/10. PR n°110 : 5 508 cellules en échec, puis 0 ; évolutions publiées de 10 393 à 4 885 ; 11 383 cellules avant comme après.
Deux séances hors dépôt | faites | 02/11 et 03/11. 30 et 25 min, jugées hors dépôt (règle 7).
Moitié orale du critère du 12/08, chronométrée | tenu | 04/11. Détail au bilan du palier 1.
Bilan du palier 1, S13 écrite | bilan fait, S13 écrite | 04/11.
Annotation du 04/11, la décision du 31/10 n'est pas réécrite : critère 1, l'examen prouverait surtout ce que le dépôt ne montre pas (gouvernance, état, tests unitaires dbt) ; critère 2, deux domaines jamais pratiqués allongent la préparation, ils ne pèsent pas vers le go ; critère 3, 5 h est sans doute court, à recalibrer en S13. Le go pour 03/2027 tient.
Constats en fin de S12 :
Constat | Date | Statut | Suite
Catalogue incomplet, fenêtre N-1 de l'évolution, espaces perdus au collage | 28/10 et 29/10 | soldés du 29 au 31/10 | PR n°105, 110 et 107.
Passage planifié du 02/11, vu absent à 14:38 | 02/11 | soldé le 04/11, sans changement | Arrivé le 02/11 à 17:04 ; retards de 7 à 9 h les 12, 19 et 26/10. Un abandon ne se conclut qu'après la fin du lundi (constat du 19/10).
`ref_seuils_dispersion.sql` renvoie au README, qui ne parle plus de dispersion depuis le 26/09 | 29/10 | ouvert | Garder ou retirer le modèle, en S13.
Trois documents de conception sans lien depuis le README (modelisation, incremental, cycle-de-vie) ; 60 tests annoncés, 61 depuis le 31/10 | 04/11 | ouvert | Une PR en S13.
Simulation d'incrémental en CI | 21/10 | glissée deux fois | S13, avec l'orchestration.
`docs/robustesse.md`, réécriture | 26/10 | reporté après l'EAEC | 11/11 ou S14.
Seuils p1/p99 par millésime | 16/10 | en attente de la livraison réelle | Propre PR, nouvel étalon daté.
Livraison DVF d'octobre | 12/08 | en attente | Absente le 02/11 à 14:38 (passage manuel vert, empreintes conformes).
Constats acceptés de la S11 | S8 à S10 | acceptés | Inchangés.
Bilan du palier 1, du 13/08 au 04/11 :
Critère du 12/08 : « En partant d'un dépôt vide, je livre un modèle en étoile testé, documenté et déployé par CI, et je justifie chaque arbitrage de modélisation à l'oral en 10 minutes. »
Moitié | Etat | Pièces
Première | tenue, avec réserve | Dépôt vide le 13/08 ; étoile les 10 et 12/10, snapshot le 13/10 ; 61 tests de données, 38 tests unitaires, signature du mart ; catalogue publié, 13 modèles sur 13 depuis le 29/10 ; construction et publication à chaque fusion depuis le 03/10, qualité à chaque PR depuis le 08/10 ; reproduction depuis un clone neuf. Réserve : `docs/modelisation.md` sans lien depuis le README.
Seconde | tenue | 04/11 : 8min45s, 10 arbitrages sur 10, manqués : aucun. Le 14/10, seules les dimensions avaient été défendues (1 min, puis 1 min 40) (annoté le 05/11 : 10 sur 10 au compte ; trois raisons inexactes sur la liste, le grain, le seuil et la fenêtre N-1, delete+insert contre merge, reprises à voix haute le 05/11).
Heures : environ 100 h de roadmap en douze semaines (bilan horaire) ; plafond dépassé de S1 à S3, tenu depuis S4.
Livrables : S1 à S3, SQL sur DuckDB, tests à la main, Python en modules et pytest ; S4 à S6, la chaîne portée dans dbt et réconciliée ; S7 et S8, README, versions épinglées, CI de publication, démonstration ; S9 et S10, CI qualité, étoile, snapshot, incrémental par millésime, Reis & Housley ch. 1 ; S11 et S12, ch. 2 à 5, validation externe, architecture, catalogue complet, défaut de l'évolution corrigé.
Glissé : la simulation d'incrémental en CI, deux fois ; la réécriture de `docs/robustesse.md` ; les seuils p1/p99 par millésime, faute de livraison ; le catalogue du glissant et de l'évolution, du 12/10 au 29/10.
Renoncé : entrepôt cloud, `dbt-utils`, autres départements, optimisation du glissant, `--warn-error-options` ; publication externe, le 08/10.

## 2026-11-05 - S13-J1 : Solder la S12, puis trancher
fait : dette S12 soldée en tête, PR n°114 : trois liens au README, 61 tests au README et dans `docs/cycle-de-vie.md`, somme horaire S12 à 5 h 18, durée du J6 ; deux décisions et la phrase de la PR n°111 ci-dessous ; Reis & Housley ch. 7 : p. 392 à 449 au total, lu jusqu'à p. 409 ; `ref_seuils_dispersion` retirée, PR n°115 : aucun lecteur, graphe 12 1 61, signature inchangée ; 1h06.
Décision sur l'ordre des cours, 05/11 :
Critère | Constat | Pèse vers
Règle 1, un cours à la fois | Reis & Housley ouvert depuis le 14/10 ; la préparation dbt serait un second cours | l'un après l'autre
Ce que le palier 2 pratique | l'ingestion maintenant (ch. 7), la modélisation et la transformation ensuite (ch. 8) | Reis & Housley d'abord
Calendrier | examen visé en 03/2027 ; préparation chiffrée demain depuis le guide 1.11 | dbt en janvier et février
Règle 2, un tiers de théorie | à environ 2 min/page, les ch. 7 et 8 pèsent quelques heures sur huit semaines | à trancher
Décision : Reis & Housley ch. 7 et 8 jusqu'en décembre, la préparation dbt en janvier et février, l'examen en mars ; la documentation de l'orchestrateur sert de référence au projet, ce n'est pas un cours.
Frontière : la documentation appliquée à collateral-lab est une référence ; un tutoriel suivi sur son propre exemple est un cours.
Règle 2 : réécrite, la lecture ouvre chaque séance mixte au rythme mesuré ; plus de ratio hebdomadaire.
Ce qui la ferait changer : une préparation dbt, chiffrée demain, qui ne tient pas en janvier et février sous le plafond ; l'entrepôt cloud rouvert par son déclencheur.
Décision sur l'entrepôt cloud, 05/11 :
Critère | Constat | Pèse vers
Règle 1 | un entrepôt cloud ouvrirait un second cours pendant Reis & Housley | attendre
Besoin | aucun entrepôt nommé, aucune date | attendre
Le projet | DuckDB en local suffit à cette échelle : médiane glissante en 0,08 s (`docs/architecture.md`, 29/10) | attendre
Décision : renoncé, jusqu'à son déclencheur.
Déclencheur : un entrepôt cloud nommé, avec une date de besoin ; ce jour-là, le ch. 6 (*Storage*) s'ouvre avec lui.
Phrase retirée en PR n°112, relue dans la PR n°111 (commit f550cd8) : elle ne nomme ni personne ni aucune organisation ; anodine, le retrait suffit.

## 2026-11-06 - S13-J2 : Chiffrer la préparation, poser les critères
fait : corrections du J1 : ligne fait remontée sous son titre, ch. 7 p. 392 à 449 ; Reis & Housley ch. 7, *Batch* et *Message and Stream Ingestion Considerations* lus, puis *Ways to Ingest Data* jusqu'à p. 437 ; préparation dbt chiffrée par domaine et critères de l'orchestrateur, ci-dessous ; 52min.
Préparation dbt, chiffrée le 06/11 depuis le guide 1.11, 31 points : 15 min par point déjà prouvé dans le dépôt, 30 min par point partiel, 1 h par point jamais pratiqué.
Domaine | Prouvé, partiel, jamais | Heures
Développer et optimiser les modèles | 4, 4, 6 | 9 h
Gouvernance des modèles | 0, 0, 3 | 3 h
Débogage | 2, 2, 1 | 2 h 30
Pipelines | 0, 1, 1 | 1 h 30
Tests | 2, 0, 1 | 1 h 30
Dépendances externes | 1, 0, 1 | 1 h 15
État | 0, 0, 2 | 2 h
Entraînement : questions d'exemple refaites, puis un examen blanc chronométré | | 2 h
Total : 22 h 45, contre 5 h le 31/10 ; sur les huit semaines du 07/01 au 03/03, environ 2 h 50 par semaine, sous le plafond de 10 h : l'ordre du 05/11 tient.
Exercices dans le dépôt : contrat et contraintes sur le mart, puis une version 2 (gouvernance) ; un test unitaire de la fenêtre N-1 d'`evolution_pct` (tests) ; `state:modified+` en CI contre le manifeste publié, puis `dbt retry` (état).
Critères du choix de l'orchestrateur, 06/11, sans conclusion (elle vient samedi) :
Critère | Fait du projet | Pèse vers
Interopérabilité | dbt gère déjà son DAG (12 modèles, 1 snapshot, 61 tests) : Dagster lit le manifeste et en fait des actifs (`dagster-dbt`) ; Airflow passe par un paquet tiers, Cosmos, ou par une commande `dbt build` | Dagster
Coût | un poste Windows : Airflow n'y tourne pas nativement, WSL2 ou conteneur (sa documentation) ; Dagster s'y installe, avec une réserve de sa documentation sur certaines intégrations | Neutre
Monolithe ou modulaire | un seul environnement épinglé, 65 paquets dans `constraints.txt` : Dagster s'y ajoute (+55 paquets, résolution pip du 06/11 sous Linux) ; Airflow et Cosmos aussi (+104), mais Airflow recommande son propre fichier de contraintes (694 épinglages) et, sous Windows, un second environnement | Neutre
Aujourd'hui contre demain | Airflow est le plus répandu des deux (3.3.2, 17/09/2026) ; Dagster, plus récent (1.13), part des actifs plutôt que des tâches | Airflow
Construire ou acheter | les deux sont libres ; Dagster et Cosmos sont portés par des éditeurs, comme dbt Core (29/10) ; Airflow par la fondation Apache ; construire, c'est garder `lancer.txt` sans outil | Neutre
Annotation du 07/11 : la ligne Coût pèse vers Dagster, son propre fait le dit (WSL2 ou conteneur pour Airflow sous Windows) ; "Neutre" ne tenait pas.

## 2026-11-07 - S13-J3 : Le pipeline, lancé par l'orchestrateur
fait : Reis & Housley ch. 7 lu en entier, p. 437 à 449 aujourd'hui ; PR n°118 : ligne Ingestion relue avec le chapitre, instantané et non différentiel ; PR n°119 : Dagster choisi contre les critères du 06/11, ligne Coût annotée, installé et épinglé (extra `orchestration`, 47 épinglages ajoutés à `constraints.txt`, aucun existant modifié ; les +55 du 06/11 comptaient aussi `dagster-dbt`), puis la chaîne de `lancer.txt` lancée par Dagster : garde de base neuve vue en rouge, puis sur base neuve, signature 11383 104651625292808720823545 ; 46min.
constat : Dagster envoie par défaut des statistiques d'usage anonymes ; l'avis ne s'est affiché qu'à la première exécution (08:59:24), la collecte continue sans message | 07/11 | soldé le 12/11 | Les couper par un `dagster.yaml` dans un `DAGSTER_HOME` hors du dépôt, ou l'accepter, en S14. Coupée le 12/11 par `dagster_home/dagster.yaml`, seul fichier versionné du dossier, dans le dépôt plutôt qu'hors de lui (PR n°126).
constat : `dagster job execute`, la commande du README, est marqué remplacé par `dg launch --job` (SupersessionWarning à chaque exécution) ; `dg` n'est pas installé | 07/11 | soldé le 12/11 | Garder la commande, ou passer à `dg` avec son paquet épinglé, en S14. Gardée le 12/11 : décision ci-dessous.

## 2026-11-09 - S13-J4 : Hors dépôt
fait : hors dépôt, 50 min.

## 2026-11-10 - S13-J5 : Hors dépôt
fait : hors dépôt, 15 min.

## 2026-11-11 - S13-J6 : La CI parcourt l'incrémental, puis clore
fait : corrections du J3 : PR n°121, 15min ; simulation de livraison en CI, PR n°122 : vue en rouge sur la stratégie naïve, 3/12, code 1, puis verte, 12/12, code 0 ; `docs/robustesse.md` réécrit, PR n°123, tableau vérifié sur le rendu de GitHub ; décision et point de contrôle ci-dessous ; 27min.
Décision du 11/11 : l'examen dbt du 31/10 est maintenu, mars 2027. Critères : préparation chiffrée, tenue en janvier-février (06/11) ; les certifications cloud envisagées recommandent 6 mois à 1 an de pratique sur leur plateforme, pas encore acquis ; dbt tourne sur les principaux entrepôts cloud. Le reste des critères est hors dépôt.
Point de contrôle S13 :
Critère | Etat | Date
Dette S12 soldée avant tout ajout | tenu | 05/11. PR n°114 : liens du README, 61 tests, bilan S12 à 5 h 18.
Ordre des cours et entrepôt cloud tranchés, datés, sans rien du client | tenu | 05/11. PR n°116 : Reis & Housley jusqu'en décembre, préparation dbt en janvier-février, examen en mars ; règle 2 réécrite ; entrepôt cloud renoncé jusqu'à un déclencheur.
Préparation dbt chiffrée domaine par domaine | tenu | 06/11. PR n°117 : 31 points du guide 1.11, 22 h 45, ~2 h 50 par semaine du 07/01 au 03/03.
`ref_seuils_dispersion` gardé avec sa raison, ou retiré | retiré, signature à l'appui | 05/11. PR n°115 : aucun lecteur, graphe 12 1 61, signature inchangée ; constat soldé (PR n°121).
Ch. 7 lu en entier, ligne Ingestion relue avec lui | tenu | 07/11. P. 392 à 449 en trois séances ; PR n°118.
Orchestrateur choisi contre des critères écrits la veille | tenu | 07/11. Critères le 06/11 (PR n°117) ; Dagster le 07/11 (PR n°119), ligne Coût annotée.
Le pipeline orchestré rend la signature | tenu | 07/11. 11383 104651625292808720823545, code 0 ; garde de base neuve vue en rouge deux fois (PR n°119) ; journal corrigé (PR n°121).
Simulation d'incrémental en CI, vue rouge une fois | tenu | 11/11. PR n°122 : 3/12, code 1, sur la stratégie naïve, puis 12/12, code 0.
Dossier relu la veille de l'EAEC, compte rendu le jour même | faits, hors dépôt | 09/11 et 10/11. 50 et 15 min (règle 7).
`docs/robustesse.md` réécrit | tenu | 11/11. PR n°123, tableau vérifié sur le rendu de GitHub.
S14 écrite | message envoyé | 11/11.
Constats en fin de S13 :
Constat | Date | Statut | Suite
Liens du README et 61 tests ; `ref_seuils_dispersion` | 04/11 et 29/10 | soldés le 05/11 | PR n°114 et 115.
Simulation d'incrémental en CI | 21/10 | soldé le 11/11 | PR n°122.
`docs/robustesse.md`, réécriture | 26/10 | soldé le 11/11 | PR n°123.
Télémétrie de Dagster ; `dagster job execute` remplacé par `dg launch --job` | 07/11 | ouverts | S14.
Passage planifié du lundi | 12, 19 et 26/10 | ouvert | 09/11 : 17h22 et vert.
Seuils p1/p99 par millésime | 16/10 | en attente de la livraison réelle | Propre PR, nouvel étalon daté.
Livraison DVF d'octobre | 12/08 | en attente | absente au passage du 09/11.
Déclencheur de l'entrepôt cloud (05/11) | 09/11 | à moitié atteint | Entrepôt nommé, date de besoin à venir.
Constats acceptés | S8 à S11 | acceptés | Inchangés.

## 2026-11-12 - S14-J1 : Solder, puis donner un domicile à Dagster
fait : dette S13, PR n°125 : ligne vide de `docs/incremental.md`, rendu vérifié sur GitHub, J6 de la S13 à 27min ; Reis & Housley ch. 8 : p. 450 à 464, le ch. 9 commence p. 560 ; `DAGSTER_HOME` dans `dagster_home/`, seul `dagster.yaml` versionné, PR n°126 : avis de télémétrie présent sur le témoin, puis à 19:48 sur le dossier du projet, `dagster.yaml` tapé dans `.dagster_home/` et déplacé après l'échec du rituel ; absent sur le dossier vidé à 20:13, signature 11383 104651625292808720823545 ; 56min.
Décision du 12/11 : `dagster job execute` est gardé, Dagster épinglé en 1.13.29 ; `dg launch --job` existe, mais `dg` s'installe à part, chez un éditeur qui passe chez Prefect. Rouverte à la prochaine montée de version de Dagster.

## 2026-11-13 - S14-J2 : Expliquer chaque ligne, puis la première panne
fait : corrections du J1 : PR n°128 et heure de la preuve, ~21min ; Reis & Housley ch. 8 : p. 465 à 479 ; module d'orchestration expliqué ligne à ligne en 5 min, 0 ligne(s) sans explication ; première panne, le contrôle face à un étalon faux, sur une branche jetable supprimée : en rouge, étape fautive `controler`, code 1, cause lue dans le journal : « RuntimeError: signature modifiee : attendue 11383 104651625292808720823546, obtenue 11383 104651625292808720823545 » ; 36min.

## 2026-11-17 - S14-J4 : Hors dépôt
fait : hors dépôt, 30 min.

## 2026-11-17 - S14-J5 : Relire à froid
fait : J3 et J4 non faits le 16/11 : les pannes 2 et 3 et `docs/orchestration.md` glissent en S15, les objectifs passent avant ; Reis & Housley ch. 8 : p. 479 à 499 ; journaux de la panne n°1 relus à froid, quatre jours après, sans rien relancer : cause retrouvée en 5 min, par  .\dagster_home\storage\6a7e217c-5a97-4f6f-a9ae-ec574a3de8ff\compute_logs ; 40 min.

## 2026-11-18 - S14-J6 : Dix arbitrages contre un chapitre, puis clore
fait : Reis & Housley ch. 8 : p. 499 à 519 ; dix arbitrages de l'oral du 04/11 face au chapitre, au brouillon : 10 confortés, 0 nuancés, 0 contredits, 0 pas traités ; point de contrôle et bilan horaire S14 ci-dessous ; S15 écrite ; 24min.
Annotation du 25/11 : les dix arbitrages repris avec leur page : 9 confortés, 0 nuancés, 0 contredits, 1 hors du livre ; delete+insert contre merge jugé par *Update patterns* (p. 523-524).
Point de contrôle S14 :
Critère | Etat | Date
Dette S13 soldée avant tout ajout | tenu | 12/11. PR n°125 : ligne vide de `docs/incremental.md`, rendu vérifié sur GitHub ; J6 de la S13 à 27 min.
Télémétrie réglée par un fichier versionné, ou acceptée | tenu après correction | 12/11. PR n°126 : `dagster_home/dagster.yaml`, seul fichier versionné du dossier ; d'abord tapé dans `.dagster_home/`, vu par le rituel ; avis absent sur le dossier vidé à 20:13 (PR n°128 et 129).
`dagster job execute` gardé ou remplacé, avec ce qui rouvrirait la question | tenu, gardé | 12/11. Rouverte à la prochaine montée de version de Dagster (PR n°127) ; le passage de l'éditeur chez Prefect, dans `docs/architecture.md` (PR n°126).
Module d'orchestration expliqué ligne à ligne, chronométré | tenu, une explication inexacte | 13/11. 5 min, aucune ligne sans explication ; `defs` donné pour l'appel du job.
Trois pannes provoquées, une par étage, lues dans le journal | 1 sur 3 | 13/11. Panne n°1, l'étalon faux : échec, étape `controler`, code 1, cause lue dans le journal. Pannes n°2 et 3 glissées en S15, J3 non fait.
Cause retrouvée à froid, dans les journaux seuls | panne n°1 en 5 min | 17/11. Repère d'une minute dépassé : constat ci-dessous.
`docs/orchestration.md` lié depuis le README | glissé | S15, avec les pannes n°2 et 3.
Ch. 8 lu 2 h 40, de la p. 450 à ~529 | 2 h, p. 450 à 519 | 18/11. 110 p., le ch. 9 commence p. 560 ; les 40 min du J3 non lues.
Séance hors dépôt | faite | 17/11. 30 min (règle 7) ; le reste se suit hors dépôt.
S15 écrite | message envoyé | 18/11.
Constats en fin de S14 :
Constat | Date | Statut | Suite
Télémétrie ; `dagster job execute` remplacé par `dg launch --job` | 07/11 | soldés le 12/11 | PR n°126 et 127.
Pannes n°2 et 3 ; `docs/orchestration.md` et son lien depuis le README | 14/11 | glissés | S15.
Panne n°1 relue en 5 min : le « où » se lit d'emblée, le « pourquoi » seulement au message complet, après le traceback de Dagster, deux fois (`STEP_FAILURE`, `RUN_FAILURE`) | 17/11 | ouvert | S15 : reproduit par la panne n°1 (règle 14), puis sa propre PR.
Passage planifié du lundi | 12, 19 et 26/10 | ouvert | 16/11 : 16h55 et vert.
Seuils p1/p99 par millésime | 16/10 | en attente de la livraison réelle | Propre PR, nouvel étalon daté.
Livraison DVF d'octobre | 12/08 | en attente | absente au passage du 16/11.
`constraints.txt` figé sous Windows : sous Linux, l'extra `orchestration` installerait `uvloop` sans version épinglée | S13 | accepté, avec déclencheur | Se rouvre le jour où la CI lance Dagster.
Déclencheur de l'entrepôt cloud (05/11) | 09/11 | à moitié atteint | Entrepôt nommé, date de besoin à venir.
Constats acceptés | S8 à S11 | acceptés | Inchangés.

## 2026-11-19 - S15-J1 : Le one-to-one, puis la panne du milieu
fait : hors dépôt, 9 min ; Reis & Housley ch. 8 : p. 519 à 532 ; bilan horaire : ce que compte une durée, en tête, S14 à ~3h27, J6 de la S14 à 24min ; panne n°2, un test dbt en échec, sur une branche jetable supprimée : échec (`RUN_FAILURE`), étape fautive `construire`, `controler` non lancée, code 1 ; cause écrite depuis le journal seul en 1 min 30 s, à chaud, dans la sortie de dbt : « [ERROR]: in test accepted_values_dim_type_bien_type_local__Maison (models\marts\etoile.yml) Got 1 result, configured to fail if != 0 » ; le message de Dagster ne dit que `CalledProcessError` et le code de retour de dbt ; dbt : PASS=70 WARN=3 ERROR=1 SKIP=0, contre 71 PASS et 3 WARN le 13/11 ; sur main, base neuve : signature 11383 104651625292808720823545 ; 41min ; compte rendu du one-to-one reporté au 23/11.

## 2026-11-23 - S15-J2 : La panne de tête, et six lignes de questionnaire
fait : compte rendu du one-to-one du 19/11, hors dépôt, 15 min ; corrections du J1 : règle du bilan horaire, étape fautive, récapitulatif de dbt ; Reis & Housley ch. 8 : p. 532 à 546 ; panne n°3, le téléchargement coupé, sans branche ni code (un fichier DVF déplacé hors du dépôt, réseau coupé avant le lancement) : en rouge, étape fautive `telecharger`, étapes en aval non exécutées, code 1 ; cause écrite depuis le journal seul en 45 secondes : « urlopen error [Errno 11001] getaddrinfo failed », trouvée dans sortie étape ; après la chute : aucune base (`Test-Path` : False), les quatre autres fichiers de `data\raw` intacts, aucun `.partiel`, données non réécrites ; fichier remis avant le réseau, base neuve : empreintes conformes, signature 11383 104651625292808720823545 ; questionnaire : 3 lignes justes sur 6, 3 réponses de lecture sur 3 ; 1heure.
Annotation du 24/11 : questionnaire vérifié contre le module : 2 lignes justes sur 6, une partielle (`check=True`), trois fausses (`In(Nothing)`, `@op`, `defs`, deuxième fois) ; réponses de lecture vérifiées contre le livre et le dépôt : 0 sur 3 (formes normales, watermark, grain de `mart_prix_m2_reference`, troisième fois).

## 2026-11-24 - S15-J3 : Finir le chapitre, relire les pannes à froid, les écrire
fait : hors dépôt, 15 min ; corrections du J2 : deux erreurs de recopie, une annotation datée ; Reis & Housley ch. 8 lu en entier, p. 546 à 559 aujourd'hui, le ch. 9 commence p. 560 ; pannes n°2 et 3 relues à froid, sans rien relancer : cause retrouvée en 1 min (n°2, cinq jours après) et 1 min (n°3, un jour après), dans Dagster ; `docs/orchestration.md` écrit, lié depuis le README, libellé de `docs/robustesse.md` à jour ; passage planifié du 23/11 : 19h19 et vert ; 1 h 07 min.

## 2026-11-25 - S15-J5 : L'entretien, puis clore
fait : hors dépôt, 10 min ; les dix arbitrages de l'oral repris avec leur page : 9 confortés, 0 nuancés, 0 contredits, 1 hors du livre ; ligne Transformation de `docs/cycle-de-vie.md` relue avec le ch. 8 (PR n°135) ; cours suivant tranché, ci-dessous ; point de contrôle et bilan horaire S15 ci-dessous ; S16 écrite ; 51 min.
Décision du 25/11 : la préparation dbt avance au 26/11, au lieu de janvier : 22 h 45 chiffrées le 06/11, environ 1 h 40 par semaine jusqu'au 03/03 ; le ch. 9, p. 560 à 608, attend avec les ch. 10 et 11 ; critères : un seul cours à la fois (règle 1), le cours qui a une date passe d'abord ; ce qui la rouvrirait : une date de besoin GCP avant mars.
Point de contrôle S15 :
Critère | Etat | Date
Pannes n°2 et 3 provoquées, cause écrite depuis le journal seul, puis retrouvée à froid | tenu | 19/11 et 23/11 : à chaud en 1 min 30 et 45 s ; à froid le 24/11, 1 min chacune.
`docs/orchestration.md` lié depuis le README, libellé de `docs/robustesse.md` à jour | tenu | 24/11, PR n°134.
Questionnaire du module | fait, 2 lignes justes sur 6 | 23/11 ; vérifié le 24/11 : une partielle, trois fausses, dont `defs` pour la deuxième fois.
Dix arbitrages avec leur page | tenu | 25/11 : 9 confortés, 0 nuancés, 0 contredits, 1 hors du livre.
Ch. 8 lu jusqu'à la p. 559, ligne Transformation relue | tenu | 24/11 et 25/11 ; 110 p. en sept séances.
Défaut vu avant d'être corrigé, dans sa propre PR | glissé | S16 : le code glisse d'abord, la semaine a perdu le J2 et le soir du J1.
Critères de « tourne seul » écrits, sans conclusion | glissé | S16.
Cours qui suit le ch. 8, tranché | tenu | 25/11, décision ci-dessus.
Séances hors dépôt | faites | 19/11, 23/11, 24/11 et 25/11 (règle 7) ; un compte rendu écrit quatre jours après.
S16 écrite | message envoyé | 25/11.
Constats en fin de S15 :
Constat | Date | Statut | Suite
Cause de `controler` enfouie derrière le traceback de Dagster | 17/11 | ouvert | S16 : reproduite par la panne n°1 (règle 14), puis sa propre PR.
Étapes qui lancent une commande : le message de Dagster ne dit que `CalledProcessError` | 23/11 | accepté, avec déclencheur | Lu à froid en 1 min deux fois le 24/11 : se rouvre si une lecture à froid dépasse la minute.
Passage planifié du lundi | 12, 19 et 26/10 | ouvert | 23/11 : 19h19, vert, près de 12 h de retard : un fait pour les critères de « tourne seul ».
Seuils p1/p99 par millésime | 16/10 | en attente de la livraison réelle | Propre PR, nouvel étalon daté.
Livraison DVF d'octobre | 12/08 | en attente | absente au passage du 23/11.
`constraints.txt` figé sous Windows, `uvloop` sans version sous Linux | S13 | accepté, avec déclencheur | Se rouvre le jour où la CI lance Dagster.
Déclencheur de l'entrepôt cloud (05/11) | 09/11 | à moitié atteint | Entrepôt nommé, date de besoin à venir.
Constats acceptés | S8 à S11 | acceptés | Inchangés.

## 2026-11-26 - S16-J1 : La dette de mémoire
fait : de mémoire, sans rien ouvrir : `In(Nothing)`, `@op`, `defs`, `check=True` : 4 justes sur 4, écarts notés ; formes normales, watermark, grain : 3 justes sur 3 ; arbitrages : snapshot du COG, une dimension à évolution lente de type 2 (p. 496) : conforté ; médiane glissante, une fenêtre glissante (p. 469) : conforté ; compte final des dix : 9 confortés, 0 nuancés, 0 contredits, 1 hors du livre ; clés naturelles tranchées dans `docs/modelisation.md` ; grain en première ligne de `mart_prix_m2_reference` et de `fct_mutations` au catalogue ; bilan horaire : la ligne S15 à 3 h 39 est la somme des jours, l'« environ 4 h 30 » du message S16 était une estimation fausse ; rituel complet : signature 11383 104651625292808720823545 ; 48 min.

## 2026-11-27 - S16-J2 : L'examen daté, la préparation ouverte, les critères
fait : corrections du J1 : PR n°138 et n°139, 10 min ; hors dépôt, 15 min ; révision dbt n°1 reportée à lundi, en QCM chronométré des 14 sous-points du domaine 1 du guide 1.11 ; critères de « tourne seul » écrits au brouillon, chacun avec son fait et sa source, sans conclusion ; `telecharger` relu : un fichier déjà présent n'est pas retéléchargé (`src/collateral/download.py`, l. 43 à 45 pour DVF, l. 75 à 77 pour le COG) ; 50 min.

## 2026-11-28 - S16-J3 : Le repli, puis la cause de votre main
fait : corrections du J2 : PR n°141, 2 min ; hors dépôt, 5 min ; panne n°1 rejouée avant correction : dans l'interface Runs, la cause en troisième ligne de STEP_FAILURE, sous l'enveloppe `DagsterExecutionStepExecutionError`, et invisible dans RUN_FAILURE avant « View full message » ; `controler` lève `dagster.Failure`, écrit de ma main et relu contre la page avant de lancer ; première version fausse (`MetadataValue` mal employé, `AttributeError` à la panne rejouée), corrigée avant le commit ; panne rejouée après : la cause en première ligne de STEP_FAILURE, attendue et obtenue en métadonnées, et en deuxième ligne de RUN_FAILURE, le traceback toujours dessous ; statut `RUN_FAILURE` et code 1 inchangés ; étalon rétabli, base neuve : `11383 104651625292808720823545`, code 0 ; commit de la correction : le module seul ; 38 min.

## 2026-11-30 - S16-J4 : La deuxième révision, puis la décision
fait : corrections du J3 : PR n°143, 2 min ; QCM du domaine 1 du guide 1.11, 14 questions en 12 min sur les 26 prévues, sans rien ouvert : 8 sur 14, erreurs aux sous-points 2, 4, 5, 6, 8 et 9 ; grille : heures de déclenchement relevées dans l'onglet Actions, aucun passage le 30/11 à 19:31 ; onglet stdout du run du 28/11 : « No log file available » sur les quatre étapes ouvertes ; décision « tourne seul » du 30/11 dans `docs/architecture.md` : la CI, avec ce qu'elle accepte et ce qui la rouvrirait ; 33 min.

## 2026-12-01 - S16-J5 : La mise en place, si la semaine la porte
fait : corrections du J4 : PR n°145 à n°147, 24 min ; passage planifié du 30/11 : 20:23, succès, 1 min 39 s ; les six erreurs du QCM : rejouées avec leurs choix, 6 sur 6, mais les réponses écrites reprennent le texte des corrections et trois laissent la moitié de la question (4, 5 et 8) : le rappel sans rien d'ouvert reste à faire, mercredi ; passage planifié chaque jour, cron `40 4 * * *` à la ligne 14 de `publication.yml`, la ligne 4 dit comment défaire ; le job installe toujours `.[dev]` seul, `DAGSTER_HOME` sans objet en CI ; README, `docs/architecture.md` et `docs/cycle-de-vie.md` disent « chaque jour » ; si la livraison est là : `collateral.download` lève l'écart d'empreinte (`empreintes.py`, l. 44 à 47) et sort en code 1 (`download.py`, l. 155 à 157), `bash -ex` arrête `lancer.txt` (`publication.yml`, l. 34) : ni chargement, ni construction, ni catalogue, et le déploiement, qui dépend de la construction (l. 55), ne part pas ; le message propose de mettre à jour les empreintes, le protocole dit de ne pas y toucher avant la mesure ; premier passage quotidien attendu le 02/12, lu mercredi ; 17 min.

## 2026-12-02 - S16-J6 : La preuve à froid, puis clore
fait : corrections du J5 : PR n°149, 5 min ; preuve à froid, sans rien relancer : run `66e730de`, après la correction : la cause se lit en première ligne de `STEP_FAILURE`, en 5 s ; run `59657e46`, avant : la cause se lisait dans la `RuntimeError` de `STEP_FAILURE`, en 7 s, contre 5 min le 17/11 : le temps tient à la pratique, la preuve tient par l'endroit ; les six erreurs du QCM, écrites sans rien ouvrir : 2 complètes (4, 9), 3 à moitié (2 : ce que dbt fait de son SQL ; 5 : le fichier du dépôt ; 6 : les trois endroits dans l'ordre), 1 blanche (8) ; premier passage quotidien : pas encore passé à 08:55 ; `docs/orchestration.md` à jour ; point de contrôle et bilan horaire S16 ci-dessous ; S17 écrite ; 19 min.
Point de contrôle S16 :
Critère | Etat | Date
Dette S15 soldée avant tout ajout : quatre lignes et trois notions de mémoire, arbitrages, clés naturelles, ligne S15 du bilan, grain au catalogue | tenu | 26/11 : 4 sur 4 et 3 sur 3, écarts notés ; 9 confortés, 0 nuancés, 0 contredits, 1 hors du livre ; clés naturelles dans `docs/modelisation.md` ; S15 à 3 h 39 ; grain en première ligne, corrigé le jour même (PR n°138 et n°139).
Défaut vu avant d'être corrigé ; cause en première ligne ; statut, code 1 et signature inchangés ; commit du module seul | tenu | 28/11, PR n°142 : avant, la cause en troisième ligne de `STEP_FAILURE` et cachée dans `RUN_FAILURE` ; après, en première ligne, attendue et obtenue en métadonnées ; `RUN_FAILURE` et code 1 inchangés ; commit du module seul.
Preuve à froid : l'endroit, puis le temps, avec sa réserve | tenu | 02/12 : première ligne de `STEP_FAILURE`, en 5 s ; réserve : le run d'avant la correction s'est lu en 7 s, la pratique fait le temps, l'endroit fait la preuve.
Examen et journées de formation | hors dépôt, glissé | 27/11 ; suite le 04/12 (règle 7).
Deux révisions dbt, écrites de mémoire puis vérifiées | partiel | 30/11 : QCM du domaine 1, 8 sur 14 en 12 min ; 01/12 : rejoué avec ses choix, pas un rappel ; 02/12 : rappel écrit, 2 complètes, 3 à moitié, 1 blanche.
Critères, puis décision datée, avec ce qu'elle accepte et ce qui la rouvrirait | tenu | 27/11 au brouillon ; décision le 30/11 (PR n°144), corrigée le soir même (PR n°145 à n°147).
Mise en place, si la semaine la porte | tenu | 01/12, PR n°148 : cron `40 4 * * *`, doc à jour ; premier passage quotidien le 02/12 : pas encore passé.
Séances hors dépôt | faites | 27/11 et 28/11 (règle 7).
Ligne S16 du bilan horaire à la somme | tenu | 02/12 : séances 48 + 50 + 38 + 33 + 17 + 19 min, corrections 10 + 2 + 2 + 24 + 5 min.
S17 écrite | message envoyé | 02/12.
Constats en fin de S16 :
Constat | Date | Statut | Suite
Cause de `controler` enfouie derrière le traceback de Dagster | 17/11 | fermé | Corrigée le 28/11 (PR n°142) ; à froid le 02/12.
Branche « signature illisible » de `controler` | 28/11 | ouvert | Sa `RuntimeError` n'a jamais été provoquée (règle 14).
Étapes qui lancent une commande : le message de Dagster ne dit que `CalledProcessError` | 23/11 | accepté, avec déclencheur | Inchangé.
Capture des journaux de calcul coupée sous Windows | 28/11 | accepté, avec déclencheur | « No log file available » sur quatre étapes le 30/11 ; Dagster 1.13.29 la coupe sans `PYTHONLEGACYWINDOWSSTDIO` ; la CI n'est pas concernée ; se rouvre si une exécution locale doit se lire dans sa sortie.
YAML avec des espaces en tête de fichier : dbt les tolère, PyYAML non | 26/11 | ouvert | Lecture stricte dans la garde du 01/12 ; au rituel avant sa troisième fois (règle 12).
Passage planifié | 12/10 | en place, à lire | Quotidien depuis le 01/12 (PR n°148) ; retards mesurés de 7 h à 13 h 06 ; se rouvre sur un passage arrivé le lendemain, ou abandonné.
Livraison DVF d'octobre | 12/08 | en attente | Empreintes conformes le 01/12 à 19:37.
`docs/robustesse.md` dit encore « le passage du lundi » | 01/12 | daté du 11/11 | Réécrit avec la livraison réelle.
Rappel remplacé par la relecture des corrections | 01/12 | ouvert | S17 : le rappel écrit avant toute correction.
Seuils p1/p99 par millésime | 16/10 | en attente de la livraison réelle | Propre PR, nouvel étalon daté.
`constraints.txt` figé sous Windows, `uvloop` sans version sous Linux | S13 | accepté, avec déclencheur | La décision du 30/11 garde la CI sans Dagster : inchangé.
Déclencheur de l'entrepôt cloud (05/11) | 09/11 | à moitié atteint | Inchangé.
Constats acceptés | S8 à S11 | acceptés | Inchangés.

## 2026-12-03 - S17-J1 : Les moitiés qui manquent, puis les premiers passages
fait : corrections du J6 : PR n°151, 6 min ; de mémoire, sans rien ouvrir (règle 19) : moitiés du 2, du 5 et du 6 : 2 sur 3, la 2 manque encore ; la 8 entière : 1 partie sur 3, les matérialisations ; écarts après vérification : ephemeral (dbt interpole le code d'un modèle ephémère dans ses modèles dépendants en utilisant une CTE), Python models (def model(dbt, session), un modèle en amont se lit par dbt.ref(), une source par dbt.source() ; chiffrage du 06/11 : 4 éprouvés repassés partiels (2, 4, 5, 6), +60 min, 22 h 45 → 23 h 45 ; passage `schedule` du 02/12 : arrivé le 03/12 à 05:17, 23 h 37 de retard sur 04:40 UTC, succès en 1 min 54 s, « empreintes conformes : 5 fichier(s) » ; celui du 03/12 : pas encore là à 07:44 ; la décision du 30/11 se rouvre : un passage arrivé le lendemain de son jour ; règle de durée écrite au bilan horaire, réserve des fusions sous la ligne S16 ; notifications : à qui a créé le workflow, puis à qui a modifié son cron en dernier, ou à qui l'a réactivé s'il était désactivé ; mes réglages : e-mail, « On GitHub » coché ce matin, échecs seuls ; 24 min.

## 2026-12-04 - S17-J2 : Le one-to-one, et la lecture écrite
fait : fusion du J1 : 6 min ; corrections du J1 : PR n°153, 8 min ; hors dépôt, 4 min ; `scripts/lire_passages.ps1` écrit de ma main depuis la documentation de l'API REST : pour chaque passage `schedule`, le créneau, l'arrivée, le retard sur 04:40 UTC, le statut, la durée ; le retard se compte sur created_at, parce qu'on mesure le temps écoulé entre le créneau prévu à 04:40 UTC et le moment où GitHub crée l’exécution planifiée ; vérifié contre jeudi : passage du 02/12 arrivé le 03/12 à 05:17, 23 h 37 de retard, retrouvé à la minute ; créneau du 03/12 : sans passage selon la commande, ou celui arrivé le 04/12 à 06:33 avec 24 h 53 de retard, indiscernable au-delà de 24 h (limite de l'en-tête) ; créneau du 04/12 : arrivé à 06:33, 0 h 53 de retard, success, 1 min 59 s ; 33 min.

## 2026-12-05 - S17-J3 : La lecture stricte des YAML
fait : fusion du J2 : 8 min ; corrections du J2 : PR n°155, 9 min ; hors dépôt, 2 min ; passage du jour par la commande : créneau du 05/12 : sans passage à 07:27 ; cas du 26/11 reproduit sur une branche jetable, supprimée : dbt parse : code 0 ; PyYAML : `ParserError`, ligne 3, colonne 1, fichier nommé : `expected '<document start>', but found '<block mapping start>'` ; lecture stricte au rituel : 10 fichiers YAML lus (.yml et .yaml), échec au premier illisible, nommé ; preuve : le cas reproduit fait échouer le rituel, etoile.yml nommé ; le cas retiré, le rituel complet rend 11383 104651625292808720823545 ; 22 min.

## 2026-12-07 - S17-J4 : Le domaine 2, puis les critères de l'alerte
fait : fusion du J3 : 5 min ; corrections du J3 : PR n°157, 6 min ; QCM du domaine 2 du guide 1.11 (gouvernance), 6 questions en 8 min, sans rien ouvert, chaque énoncé relu et son mot qui décide noté : 4 sur 6 ; ratées : 4 et 5 ; réécrites sans les choix avant la correction ; écarts après correction : Q4, un avertissement par défaut et une erreur seulement s'il est promu, un modèle déprécié reste construit ; Q5, une view accepte un contrat mais jamais de contrainte, ni appliquée ni changée en test ; passages par la commande : `creneau 2026-12-05 | arrive 2026-12-05 14:43 Paris | retard 9 h 03 | success | 1 min 52 s` ; `creneau 2026-12-06 | arrive 2026-12-06 14:55 Paris | retard 9 h 15 | success | 1 min 57 s` ; `creneau 2026-12-07 | arrive 2026-12-07 17:13 Paris | retard 11 h 33 | success | 2 min 3 s` ; critères de la preuve d'alerte écrits au brouillon, chacun avec son fait et sa source, sans conclusion ; 30 min.

## 2026-12-08 - S17-J5 : La branche jamais provoquée
fait : fusion du J4 : 5 min ; corrections du J4 : PR n°160, 14 min ; passage du jour par la commande : `creneau 2026-12-08 | arrive 2026-12-08 16:53 Paris | retard 11 h 13 | success | 2 min 16 s` ; « signature illisible » de `controler` provoquée sur une branche jetable, sans fichier modifié : base neuve, `controler` seul (op-selection controler), run f22e2073 ; la cause se lit en ligne 7 de `STEP_FAILURE` et en ligne 34 de `RUN_FAILURE` ; statut `failure` ; code 1 ; cause lue : `_duckdb.IOException: IO Error: Cannot open database "C:\Users\brzus\dev\collateral-lab\collateral.duckdb" in read-only mode: database does not exist` ; verdict : défaut à corriger en S18, la cause derrière la pile comme avant le 28/11, et un « que faire » qui ne correspond pas à la cause ; base neuve puis chaîne complète sur main : signature inchangée 11383 104651625292808720823545 ; rien de commité ; 16 min.

## 2026-12-09 - S17-J6 : La semaine des passages, puis clore
fait : fusion du J5 : 8 min ; à froid, sans rien ouvrir (règle 19) : 4 sur 5 en 5 min, la 2 et la 8 du domaine 1 et la Q4 justes, la Q5 fausse une troisième fois ; vérifiées ensuite ; passages par la commande, du 02 au 09/12 : 8 créneaux attendus, 6 arrivés, le 03/12 sans passage, le 09/12 pas encore là à 10:15 ; plus long retard : 23 h 37, créneau du 02/12 ; tous en succès ; la décision du 30/11 rouverte le 03/12, écrit dans `docs/architecture.md` ; point de contrôle et constats ci-dessous ; ligne S17 du bilan à la somme ; S18 : message envoyé ; 31 min.
Point de contrôle S17 :
Critère | Etat | Date
Dette S16 soldée avant le code : moitiés de la 2, de la 5 et de la 6 et la 8 entière redites de mémoire, puis vérifiées ; chiffrage à jour ; règle de durée écrite, avec la réserve des fusions | tenu | 03/12, PR n°152 : moitiés 2 sur 3, la 2 manque ; la 8 : 1 partie sur 3 ; chiffrage 22 h 45 → 23 h 45 ; règle et réserve au bilan.
Chaque passage `schedule` noté, à la main les deux premiers, par la commande ensuite, une date absente notée | tenu | 03/12 à la main ; commande le 04/12 (PR n°154), retrouvant jeudi à la minute ; du 04 au 09/12 par la commande ; créneau du 03/12 sans passage.
Notifications : la documentation, puis les réglages | tenu | 03/12 : créateur du workflow, puis dernier auteur du cron, ou qui le réactive ; e-mail, « On GitHub », échecs seuls.
Lecture stricte des YAML : vue échouer sur le cas du 26/11, au rituel, fichier nommé, passe sur `main`, signature inchangée | tenu | 05/12, PR n°156, corrigée par la n°157 : `dbt parse` code 0, PyYAML `ParserError` ligne 3 ; 10 fichiers lus.
Branche « signature illisible » vue tomber | tenu, défaut trouvé | 08/12, PR n°161 : run `f22e2073`, cause en ligne 7 de `STEP_FAILURE` et 34 de `RUN_FAILURE` ; à corriger en S18 (règle 14).
Domaine 2 au rythme de l'examen, ratées réécrites avant la correction, puis redites à froid | partiel | 07/12 : 4 sur 6 en 8 min, Q4 et Q5 réécrites avant la correction ; 09/12 à froid : 4 sur 5 en 5 min, la Q5 fausse une troisième fois.
Critères de la preuve d'alerte, sans conclusion | partiel : retouches du 07/12 à faire | 07/12, au brouillon : quel échec provoquer, sans toucher aux empreintes et sans le mêler à une livraison ; sur quel passage : planifié ou lancé à la main ; ce qui doit arriver, où, et en combien de temps ; comment revenir en arrière.
Hors dépôt | tenu | 04/12 (règle 7).
Ligne S17 du bilan horaire à la somme, fusions comprises | tenu | 09/12 : 198 min jusqu'au J5, plus la ligne du jour.
S18 écrite | message envoyé | 09/12.
Constats en fin de S17 :
Constat | Date | Statut | Suite
Branche « signature illisible » de `controler` : la cause derrière la pile de Dagster | 08/12 | ouvert, reproduit | Base neuve et `--op-selection controler` ; à corriger en S18 (règle 14).
Conseil de `db.py` (« fermez les autres sessions DuckDB ») donné aussi pour une base absente | 08/12 | ouvert | Vu dans la chute du 08/12 ; avec le défaut de `controler`.
Étalon illisible : `controler` le lit après la signature (l. 58), chemin jamais vu tomber | 08/12 | ouvert | Une seule cause à la fois : après le défaut de `controler`.
Décision du 30/11 (tourne seul) | 03/12 | rouverte | Passage du 02/12 arrivé le 03/12 (23 h 37) ; créneau du 03/12 sans passage ; du 04 au 08/12 : tenu, sans passage le 09/12 à 10:03 ; la suite en S18.
YAML avec des espaces en tête de fichier : dbt les tolère, PyYAML non | 26/11 | soldé | 05/12, PR n°156 : lecture stricte au rituel.
Nettoyage lancé avant la fusion : PR n°158 fermée sans fusion, commit hors garde (n°159) | 07/12 | fermé | 08/12 : le nettoyage vérifie la fusion avant de supprimer ; journal rétabli par la PR n°160.
Rappel remplacé par la relecture des corrections | 01/12 | ouvert | Règle 19 appliquée le 03/12 et le 07/12 ; réécriture du 07/12 faite d'options recopiées, sans le pourquoi ; 09/12 : 5 sur 5 noté pour 4 sur 5.
Étapes qui lancent une commande : le message de Dagster ne dit que `CalledProcessError` | 23/11 | accepté, avec déclencheur | Inchangé.
Capture des journaux de calcul coupée sous Windows | 28/11 | accepté, avec déclencheur | Inchangé.
Livraison DVF d'octobre | 12/08 | en attente | Empreintes conformes à chaque passage, la dernière fois le 08/12 à 19:31.
`docs/robustesse.md` dit encore « le passage du lundi » | 01/12 | daté du 11/11 | Réécrit avec la livraison réelle.
Seuils p1/p99 par millésime | 16/10 | en attente de la livraison réelle | Inchangé.
`constraints.txt` figé sous Windows, `uvloop` sans version sous Linux | S13 | accepté, avec déclencheur | Inchangé.
Déclencheur de l'entrepôt cloud (05/11) | 09/11 | à moitié atteint | Inchangé.
Constats acceptés | S8 à S11 | acceptés | Inchangés.

## 2026-12-10 - S18-J1 : Deux corrections, la Q5, puis l'examen
fait : fusion du J6 : 8 min ; corrections du J6 : PR n°163, 2 min ; Q5 de mémoire, sans rien ouvrir (règle 19) : juste, puis vérifiée contre la page constraints de dbt ; raison : dbt ignore la contrainte et ne l'applique pas dans le DDL lors de la création de la vue, car une vue est une requête SQL enregistrée, sans lignes stockées : une contrainte se vérifie quand des lignes sont écrites dans une table, et une vue n'en contient aucune ; passages : le 09/12 arrivée à 19:23, retard de 13 h 43, en succès, le 10/12 sans passage à 08:25 ; hors dépôt, 7 min ; 7 min.

## 2026-12-11 - S18-J2 : Le défaut de « signature illisible »
fait : fusion du J1 : 5 min ; corrections du J1 : PR n°164, 3 min ; passages : le 10/12 arrivée à 21:10, retard de 15 h 30, en succès, le 11/12 sans passage à 17:59 ; défaut rejoué avant correction, base absente et `controler` seul : « signature illisible » en ligne 3 de STEP_FAILURE et 30 de RUN_FAILURE, la cause DuckDB en lignes 7 et 34, les repères du 08/12 ; `controler` lève `dagster.Failure` : la description prend la première exception de la trace, le code de retour, stdout et stderr vont en métadonnées ; relu contre le commit du 28/11 avant de lancer ; défaut rejoué après (run `f9502836`) : la cause en ligne 1 de STEP_FAILURE et 2 de RUN_FAILURE ; statut FAILURE, code 1 ; limite : un avertissement écrit sur stderr avant la trace serait pris pour la cause ; incident : le PYTHONPATH d'une copie de travail resté posé, rituel en échec sur RACINE et chaîne rejouée sur la copie, refait dans un terminal neuf ; base neuve, chaîne entière, sur la branche : 11383 104651625292808720823545, code 0 ; commit de la correction : src/collateral/orchestration.py ; 76 min.

## 2026-12-12 - S18-J3 : « Tourne seul », les critères rouverts
fait : fusion du J2 : 6 min ; corrections du J2 : PR n°165, 3 min ; passages : le 11/12 arrivée à 22:23, retard de 16 h 43, en succès, le 12/12 pas encore passé à 08:20 ; critères de « tourne seul » au brouillon, sans conclusion, dans mes notes : quatre voies, chacune avec ses quatre critères en questions et ses faits ; six questions ouvertes ; 17 min.

## 2026-12-14 - S18-J4 : Le domaine 3, puis la décision
fait : fusion du J3 : 5 min ; corrections du J3 : PR n°166, 3 min ; domaine 3 au rythme de l'examen : 4 sur 6 en 9 min, ratées Q5 et Q6, réécrites sans les choix avant la correction : Q5 juste sur l'effet, sans la raison ; Q6 à moitié, dbt build sans les descendants ; correction vérifiée contre la documentation : Q5, l'ordre de priorité des flags : ligne de commande, puis variable d'environnement, puis dbt_project.yml ; Q6, le + après le nom pour prendre les descendants, et build plutôt que test pour reconstruire ; passages : le 12/12 arrivée à 21:04, retard de 15 h 24, en succès, le 13/12 arrivée à 20:29, retard de 14 h 49, en succès, le 14/12 pas encore passé à 15:03 ; décision de "tourne seul" datée du 14/12 dans `docs/architecture.md` : maintien de la CI planifiée dans GitHub Actions ; relue contre les critères du 12/12 avant la fusion, sans changement ; 42 min.

## 2026-12-15 - S18-J5 : Le « que faire » de db.py
fait : fusion du J4 : 5 min ; corrections du J4 : PR n°167, 1 min ; passages : le 14/12 arrivée à 22:34, retard de 16 h 54, en succès, le 15/12 pas encore passé à 19:08 ; conseil faux reproduit avant correction : base absente, `fermez les autres sessions DuckDB - console Python, extension VS Code, autre terminal - puis relancez.` et code 1 ; base tenue par une autre session, `IO Error: Cannot open file "C:\Users\brzus\dev\collateral-lab\collateral.duckdb": Le processus ne peut pas accéder au fichier car ce fichier est utilisé par un autre processus.`, `fermez les autres sessions DuckDB - console Python, extension VS Code, autre terminal - puis relancez.` et code 1 ; un « que faire » par cause dans `db.py`, relu contre la documentation de DuckDB avant de lancer ; rejoué après : session concurrente, `fermez les autres sessions DuckDB - console Python, extension VS Code, autre terminal - puis relancez.` ; base absente (après la fusion), `construisez la base en suivant la section "Lancer" du README.`, code 1 ; base neuve, chaîne entière : 11383 104651625292808720823545, code 0 ; commit de la correction : `src/collateral/db.py` ; constat pour le J6 : la description de `controler` prend la première exception, le conseil de `db.py` n'y apparaît pas ; 22 min.

## 2026-12-16 - S18-J6 : À froid, l'alerte, puis clore
fait : fusion du J5 : 4 min ; corrections du J5 : PR n°168, 3 min ; à froid, sans rien ouvrir (règle 19) : 2 sur 3 en 4 min ; vérifiées ensuite, écart : la Q5 du domaine 3 à moitié, l'ordre de priorité sans son effet dans le scénario ; passages par la commande, du 10 au 16/12 : 7 créneaux attendus, 6 arrivés, `creneau 2026-12-15 | arrive 2026-12-16 01:43 Paris | retard 20 h 03 | success | 1 min 51 s`, 16/12 pas encore là à 09:22 ; plus long retard : 20 h 03, créneau du 15/12, arrivé le 16/12 à 01:43, après minuit : déclencheur de la décision du 14/12 atteint, décision rouverte ; tous en succès ; critères d'alerte : Un écart d’empreinte provoque un code 1. Une panne provoquée est interdite sur main, le destinataire dépend du déclencheur. Le passage planifié utilise le dernier commit de la branche par défaut, E-mail et « On GitHub », échecs seuls. Aucun délai de réception documenté ou mesuré, Le déploiement dépend de la réussite de la construction. ; décision de la preuve : rédigée, non commitée, hors de la PR n°168, glisse en S19 ; ligne S18 du bilan horaire : 249 min, écrite le 17/12 ; S19 écrite, envoi après vérification ; 30 min.
Point de contrôle S18 :
Critère | Etat | Date
Dette S17 soldée avant le code : ligne S17 du bilan horaire à 3 h 57, domaine 2 du point de contrôle à « partiel », 4 sur 5 | tenu | 10/12, PR n°163.
Q5 du domaine 2 redite de mémoire, vérifiée contre la documentation de dbt, sa raison écrite | tenu | 10/12, PR n°163 : juste ; 16/12, à froid : juste.
Examen réservé au plus tard le 11/12, la date choisie après le compte de ce qui reste | non tenu | 10/12 : non réservé, par décision ; le détail reste hors dépôt (règle 7).
Défaut de « signature illisible » vu avant d'être corrigé ; après : cause en première ligne de `STEP_FAILURE`, statut et code 1 inchangés, signature inchangée, commit du module seul | tenu | 11/12, PR n°164, commit `b16f3ec` : avant : en ligne 3 de STEP_FAILURE et 30 de RUN_FAILURE, la cause DuckDB en lignes 7 et 34, après : la cause en ligne 1 de STEP_FAILURE et 2 de RUN_FAILURE ; statut FAILURE, code 1
Critères de « tourne seul » réécrits avec les faits, puis décision datée, relue contre eux avant la fusion | tenu | 12/12, PR n°165 ; 14/12, PR n°166 ; corrigée le 15/12, PR n°167 : la ligne « Mise en place », « Tranchée le 14/12 », un doublon, un accord, une ligne citée ; rouverte le 16/12.
Domaine 3 au rythme de l'examen, ratées réécrites avant la correction, puis redites à froid | partiel | 14/12, PR n°166 : 4 sur 6 en 9 min, ratées Q5 et Q6 ; 16/12, à froid : la Q6 juste, la Q5 à moitié, l'ordre sans l'effet.
Chaque passage de la semaine lu par la commande | tenu | 10 → 16/12 : 7 créneaux attendus, 6 arrivés, tous en succès ; plus long retard : 20 h 03, créneau du 15/12, arrivé le 16/12 à 01:43, après minuit : déclencheur de la décision du 14/12 atteint ; le 16/12 pas encore là à 09:22.
« Que faire » de `db.py` corrigé, les deux chutes provoquées | tenu | 15/12, PR n°167, commit `666e2ea` : avant : base absente, `fermez les autres sessions DuckDB - console Python, extension VS Code, autre terminal - puis relancez.` et code 1 ; base tenue par une autre session, `IO Error: Cannot open file "C:\Users\brzus\dev\collateral-lab\collateral.duckdb": Le processus ne peut pas accéder au fichier car ce fichier est utilisé par un autre processus.`, `fermez les autres sessions DuckDB - console Python, extension VS Code, autre terminal - puis relancez.` et code 1, après : session concurrente, `fermez les autres sessions DuckDB - console Python, extension VS Code, autre terminal - puis relancez.` ; base absente (après la fusion), `construisez la base en suivant la section "Lancer" du README.`, code 1.
Critères d'alerte retouchés, puis décision de la preuve | partiel | 16/12 : critères retouchés, dans les notes ; décision rédigée, non commitée, hors de la PR n°168 ; glisse en S19, après la nouvelle décision « tourne seul ».
Chaque résultat compté sur les réponses avant d'être écrit | non tenu | J1 : durée comptée deux fois (16 au lieu de 7). J2 : durée écrite « 1 h 16 min », que la somme ne sait pas lire (76). J3 : numéro de PR (164 au lieu de 165), corrections (7 min au lieu de 3), clause des passages incomplète, durée (20 au lieu de 17). J4 : date du titre (2026-14-12), « 8 min » pour 9 comptées, durée (45 au lieu de 42). Sur la décision, quatre retouches, dont la ligne « Mise en place », venue du gabarit de la relecture, et le doublon du 10/12, passé à la vérification. J5 : les fichiers d'un autre commit, une case vide (preuve faite après la fusion), « et 1 ». J6 : la décision de la preuve et la ligne S18 du bilan horaire notées faites sans être dans le dépôt, une heure de passage non observée.
Ligne S18 du bilan horaire à la somme, fusions comprises | non tenu le 16/12 | 16/12 : 212 min jusqu'au J5, plus 37 pour le J6, soit 249 min (4 h 09) ; ligne écrite le 17/12.
S19 écrite | tenu | 16/12, envoyée après la vérification.
Hors dépôt | tenu | 16/12 (règle 7).
Constats en fin de S18 :
Constat | Date | Statut | Suite
Branche « signature illisible » de `controler` : la cause derrière la pile de Dagster | 08/12 | corrigée le 11/12 (PR n°164) | Limite : un avertissement écrit sur stderr avant la trace serait pris pour la cause.
Conseil de `db.py` (« fermez les autres sessions DuckDB ») donné aussi pour une base absente | 08/12 | corrigé le 15/12 (PR n°167) | Les trois cas prouvés, la base absente après la fusion.
Étalon illisible : `controler` le lit après la signature (l. 58), chemin jamais vu tomber | 08/12 | ouvert | En S19, sur une base construite.
Décision « tourne seul » (30/11, puis 14/12) | 03/12 | rouverte le 16/12 | Tranchée le 14/12 (maintien, PR n°166), corrigée le 15/12 (PR n°167) ; rouverte le 16/12 : créneau du 15/12 arrivé le 16/12 à 01:43, 20 h 03 de retard ; la preuve d'alerte attend la nouvelle décision. Re-décision en S19-J2.
Rappel remplacé par la relecture des corrections | 01/12 | ouvert | 14/12 : Q5 réécrite avec l'effet sans la raison, Q6 sans le « + » ; 16/12, à froid : la Q5 du domaine 2 et la Q6 justes, la Q5 du domaine 3 avec la raison, sans l'effet.
Description de `controler` : la première exception de la trace ; le filtre (`orchestration.py`, l. 62) écarte les lignes « cause » et « que faire » de `db.py`, qui commencent par une espace | 15/12 | ouvert | Reproduit en S19-J3, corrigé en S19-J5, premier à glisser.
Détection du verrou au libellé du message de DuckDB | 15/12 | ouvert | En S20.
Un créneau sans passage ne produit aucune notification : qui le constate, et quand | 14/12 | ouvert | Dans la re-décision (S19-J2), puis dans la preuve (S19-J5).
Minutes comptées deux fois dans la durée finale | 10/12 | ouvert | En S19-J1 : l'option de durée tranchée.
Étapes qui lancent une commande : le message de Dagster ne dit que `CalledProcessError` | 23/11 | accepté, avec déclencheur | Inchangé.
Capture des journaux de calcul coupée sous Windows | 28/11 | accepté, avec déclencheur | Inchangé.
Livraison DVF d'octobre | 12/08 | en attente | Empreintes conformes à chaque passage, la dernière fois le 16/12 à 01:43 (créneau du 15/12).
`docs/robustesse.md` dit encore « le passage du lundi » | 01/12 | daté du 11/11 | Réécrit avec la livraison réelle.
Seuils p1/p99 par millésime | 16/10 | en attente de la livraison réelle | Inchangé.
`constraints.txt` figé sous Windows, `uvloop` sans version sous Linux | S13 | accepté, avec déclencheur | Inchangé.

## 2026-12-17 - S19-J1 : Les corrections du J6, puis la Q5
fait : fusion du J6 : 4 min ; corrections du J6 : PR n°169, comprises ; à froid, sans rien ouvrir (règle 19) : la Q5 du domaine 3, valeur de ligne de commande -> variable d'environnement -> variable définie dans `dbt_project.yml` ; vérifiée ensuite contre Environment variable configs (https://docs.getdbt.com/reference/global-configs/environment-variable-configs?version=1.11), écart : le scénario non rappelé avant de rouvrir l'énoncé (le job de CI pose la variable d'environnement, sans option en ligne de commande), donc « la ligne de commande s'applique » au lieu de la variable d'environnement (False), et l'effet sur l'exécution non écrit ; passages : le 16/12 arrivée à 16:37, retard de 10 h 57, succès, le 17/12 arrivé à 12:14, retard de 6 h 34, succès ; règle de durée : option « comprises » retenue, écrite au bilan horaire (règle du 17/12) ; section 9 lue avant chaque commit ; 37 min.

## 2026-12-18 - S19-J2 : Le one-to-one, puis « tourne seul » re-décidé
fait : fusion du J1 : 5 min ; corrections du J1 : PR n°170, comprises ; hors dépôt, 3 min ; passages : le 18/12 arrivé à 11:47, retard de 6 h 07, en succès ; critères du 12/12 complétés avec les faits du 02 au 18/12 ; décision du 19/12 : maintien de la CI planifiée par GitHub Actions, relue contre les critères avant la fusion ; séance coupée : le 18/12 de 16:28 à 16:34, puis le 19/12 de 08:21 à 08:36 ; section 9 lue avant chaque commit ; 21 min.

## 2026-12-19 - S19-J3 : Le conseil perdu, puis l'étalon illisible
fait : fusion du J2 : 5 min ; corrections du J2 : PR n°171, comprises ; passages : le 19/12 arrivée à 11:17, retard de 5 h 37, succès ; conseil perdu, base absente, `controler` seul : la cause en ligne 1 de `STEP_FAILURE`, le « que faire » de `db.py` absent de toute la sortie (seulement dans les métadonnées `stderr` du `Failure`, que la commande n'affiche pas), statut `failure`, code 1 ; base reconstruite, chaîne entière : 11383 104651625292808720823545, code 0 ; étalon mal formé, `controler` seul : `DagsterExecutionStepExecutionError` en tête de `STEP_FAILURE`, la cause (`UnicodeDecodeError`, `orchestration.py` l. 75) juste en dessous, sans nommer le fichier, `failure`, code 1 ; étalon vide : « signature modifiee : attendue , obtenue 11383 104651625292808720823545 » en tête de `STEP_FAILURE` (l. 77), un message qui accuse la signature, `failure`, code 1 ; étalon rétabli : 11383 104651625292808720823545, code 0 ; chute pas propre, deux défauts pour la S20 (règle 14) : l'exception de lecture non rattrapée, et « signature modifiee » pour un étalon vide ; rien de commité sur la branche jetable ; section 9 lue avant chaque commit ; 15 min.

## 2026-12-21 - S19-J4 : Le domaine 4, puis l'examen
fait : fusion du J3 : 4 min ; corrections du J3 : PR n°172, comprises ; domaine 4 au rythme de l'examen : 4 sur 6 en 11 min, ratées : Q5 et Q6 (dbt clone) ; réécrites avant la correction, mais en rechoisissant parmi les choix restants au lieu de répondre sans eux : 0 sur 2 ; vérifiées ensuite contre About dbt clone command (https://docs.getdbt.com/reference/commands/clone), écarts : Q5, « échec » puis « copie complète » au lieu d'une vue pointeur (`select * from` l'objet source), faute de zero-copy clone, et Q6, « remplacée » puis « échec » au lieu d'une relation laissée telle quelle, que seul `--full-refresh` recrée ; page de l'examen relue à 08:51 : version 1.11, guide au texte « dbt Core 1.11 », à l'adresse en « version-1-12 » ; date butoir choisie, « prêt » non défini et ce qui se passe à la butoir non écrit, hors dépôt, 2 min ; passages relevés à 08:55 : le 20/12 arrivée à 11:23, retard de 5 h 43, succès, le 21/12 pas encore là à 08:55 ; section 9 lue avant chaque commit ; 27 min.

## 2026-12-22 - S19-J5 : La preuve d'alerte, puis la description de controler
fait : fusion du J4 : 2 min ; corrections du J4 : PR n°173, comprises ; « prêt » et date butoir tranchés, hors dépôt, 3 min ; passages relevés à 14:19 : le 21/12 arrivée à 13:18, retard de 7 h 38, succès, le 22/12 arrivée à 13:03, retard de 7 h 23, succès ; points de fond de la décision du 19/12 ajoutés ; décision de la preuve d'alerte du 22/12 dans la même PR, renvois corrigés, créneau sans passage (moi, le lendemain), relue contre ses critères avant la fusion ; conseil perdu rejoué, base mise de côté, `controler` seul : ligne 1, conseil absent, `failure`, code 1 ; correction : la dernière exception et les lignes qui la suivent, lues après le dernier en-tête de trace ; rejoué : la cause se lit ligne 2, le conseil se lit ligne 3, `failure`, code 1 ; limite du 11/12 : non reproduite (ligne d'essai placée dans le `with`, jamais exécutée base absente : description identique au rejeu sans essai) ; après la correction, essai placé avant le `with` : cause et conseil en lignes 2 et 3, avertissement non relevé dans `stderr`, réglée à la lecture du code seulement ; base remise, `controler` seul : 11383 104651625292808720823545, code 0 ; rituel complet avant le commit du correctif : chaîne vérifiée (`collateral.load`, `dbt build`, 61 tests), signature inchangée ; section 9 lue avant chaque commit ; 44 min.

## 2026-12-23 - S19-J6 : À froid, puis clore
fait : fusion du J5 : 4 min ; corrections du J5 : PR n°175, comprises ; à froid, sans rien ouvrir (règle 19) : 1 juste, 2 à moitié sur 3 en 8 min ; correction sourcée ensuite (dbt : Environment variable configs, Failing fast, build, About dbt clone command), écarts : la Q5 du domaine 3 (ordre juste, scénario faux, une option en ligne de commande au lieu de la variable posée par le job de CI, effet absent), le scénario 1 de `dbt clone` (pourquoi de `fct_commandes` non écrit), le scénario 2 (`dim_clients` et `--state` oubliés) ; passages par la commande, du 17 au 23/12, relevés à 08:59, heure de Paris : 7 créneaux attendus, 6 arrivés le jour même, tous en succès, le 23/12 pas encore arrivé à 08:59 ; plus long retard : 7 h 38 pour le créneau du 21/12, arrivé à 13:18 ; aucun déclencheur de la décision du 19/12 constaté au relevé ; point de contrôle et constats recoupés avec les PR n°169 à 174, corrections du J5 dans la PR n°175 ; bilan horaire « à Semaine 19 », ligne S19 à 222 min (3 h 42) ; S20 écrite hors dépôt, envoyée après la vérification ; section 9 lue avant chaque commit ; 46 min.
Point de contrôle S19 :
| Critère | État | Date et preuve |
|---|---|---|
| Corrections du J6 de la S18 dans le dépôt en ouverture | tenu | 17/12, PR n°169, commit `9840e58`. Entrée du 16/12 corrigée, bilan « à Semaine 18 », ligne S18 à 249 min (4 h 09) et mention « Rouverte le 16/12 » dans `docs/architecture.md`. |
| Option de durée tranchée | tenu | 17/12, PR n°169. Les corrections sont comprises dans la séance. La PR n°170 applique la règle au J1. Le 21/12, la PR n°172 rétablit le décompte séparé du temps hors dépôt. |
| Q5 du domaine 3 redite de mémoire avec son effet dans le scénario, puis vérifiée | partiel | 17/12, PR n°169, rectifiée le 19/12 par la n°170. Ordre rappelé, scénario oublié, valeur retenue erronée et effet non écrit. Vérification dans la documentation de dbt. Le 23/12 à froid, l'ordre juste, le scénario faux (option en ligne de commande au lieu de la variable posée par le job de CI), l'effet absent pour la troisième fois. |
| « Tourne seul » re-décidé, daté et relu contre ses critères avant fusion, avec ses limites et ses conditions de réouverture | tenu | 19/12, PR n°170, date rectifiée par la n°171, complément du 22/12 par la n°173. CI planifiée maintenue. L’arrivée doit précéder minuit à Paris. Je relève les créneaux jusqu’à la veille chaque matin après 04:40 UTC. Un jour manqué, une désactivation ou l’absence confirmée d’une notification attendue rouvre la décision. |
| Conseil perdu vu sur la base absente | tenu | 19/12, PR n°171, relevé rectifié le 21/12 par la n°172 et confirmé le 22/12 par la n°174. Avec `controler` seul, cause en ligne 1 de `STEP_FAILURE`, conseil absent de la description et présent dans `stderr`. Statut `failure`, code 1. |
| Étalon illisible vu tomber sur une base construite, endroit de la cause noté | tenu | 19/12, PR n°171, relevé rectifié par la n°172. Base reconstruite, `UnicodeDecodeError` juste sous `DagsterExecutionStepExecutionError` dans `STEP_FAILURE`, sans nom de fichier. Étalon vide annoncé comme une signature modifiée. Les deux essais échouent avec le code 1. Étalon rétabli, signature inchangée et code 0. |
| Domaine 4 au rythme de l’examen, ratées réécrites avant la correction, puis redites à froid | partiel | 21/12, PR n°172, relevé rectifié le 22/12 par la n°173. 4 sur 6 en 11 min. Q5 et Q6 réécrites avec les choix restants, 0 sur 2. Le 23/12 à froid, sur deux scénarios nouveaux : le premier juste (vue pointeur, clone sans copie), le second à moitié (`--full-refresh` juste, `dim_clients` et `--state` oubliés). |
| Version de l’examen relue après le 18/12 | tenu | 21/12 à 08:51, PR n°172, rectifiée par la n°173. La page indique 1.11 et le texte du guide « dbt Core 1.11 ». L’adresse contient « version-1-12 ». |
| « Prêt » et date butoir tranchés | tenu | 22/12, PR n°174, après la rectification du J4 dans la n°173. Le détail reste hors dépôt (règle 7). |
| Décision de la preuve d’alerte commitée, relue contre la décision du 19/12 et ses critères, renvois justes | partiel | 22/12, PR n°173, commit `f3dad9f`. La PR n°174 atteste la relecture contre les critères avant fusion. La mention explicite de la relecture contre la décision du 19/12 figure dans la PR n°175, encore ouverte au relevé. Restent à vérifier les dates des deux copies citées (« copie du 03/11 », « copie du 22/09 »). |
| Description de `controler` corrigée, cause et conseil visibles, statut et code 1 inchangés, signature inchangée | tenu | 22/12, PR n°174, commit `221b5c4`. Base absente, cause en ligne 2 et conseil en ligne 3 de `STEP_FAILURE`, statut `failure` et code 1. Base remise, `controler` seul donne `11383 104651625292808720823545` et le code 0. |
| Chaque passage de la semaine lu par la commande, ses déclencheurs dans la sortie | partiel | Du 17 au 23/12 à 08:59, 7 créneaux attendus, 6 arrivés le jour même et 6 succès. Maximum de 7 h 38 le 21/12. Le 23/12 reste en cours. Les relevés des PR n°169 à 174 et celui du jour permettent la comparaison. La commande ne signale pas encore les déclencheurs. |
| Chaque « fait » vérifié contre le dépôt avant d’être écrit, section 9 lue | non tenu | Les cinq entrées signalent la lecture de la section 9. Les vérifications suivantes ont relevé des écarts. J1 (PR n°170), corrections chiffrées à part et Q5 déclarée sans écart. J2 (n°171 et 172), décision redatée du 19/12, succès omis, séance ramenée de 24 à 21 min et temps hors dépôt séparé. J3 (n°172), conseil annoncé visible, étalon mal formé annoncé en succès et chute dite propre. J4 (n°173), 4 sur 6 à l’examen confondu avec 0 sur 2 à la réécriture avec les choix, version du guide et décision sur « prêt » rectifiées. J5 (n°174, rectification dans la n°175), essai initial placé dans le `with` inaccessible et avertissement non relevé dans `stderr` après correction. La n°175 précise aussi la source des délais de publication (`generated_at` du catalogue comparé au commit de fusion) et la relecture de la décision. J6, relevés avant le commit : des constats annoncés sans leur bloc et un total compté sur une ligne non enregistrée. |
| Ligne S19 du bilan horaire à la somme | tenu | 23/12, par la commande de somme : J1 41, J2 29, J3 20, J4 33, J5 49 et J6 50 min, soit S19 à 222 min (3 h 42). |
| S20 écrite | tenu | 23/12 : disponibilités et contenu écrits hors dépôt, message envoyé après la vérification. |
| Hors dépôt | tenu | 18 et 19/12, PR n°170 et n°172. 21 et 22/12, PR n°173 et n°174 (règle 7). |
Constats en fin de S19 :
| Constat | Date | Statut | Suite |
|---|---|---|---|
| Limite de la description de `controler` : un avertissement écrit sur stderr avant la trace pris pour la cause | 11/12 | réglée à la lecture du code le 22/12 (PR n°174), pas vue tomber puis tenir | En S20 : rejouée sur commande, avant et après la correction, l'avertissement relevé dans stderr. |
| Étalon mal formé : `UnicodeDecodeError` non rattrapée (`orchestration.py`, l. 75), le fichier non nommé | 19/12 | ouvert | En S20 (règle 14). |
| Étalon vide : « signature modifiee : attendue , obtenue … » (l. 76-77), un message qui accuse la signature | 19/12 | ouvert | En S20 (règle 14). |
| Description de `controler` : la première exception de la trace, le conseil de `db.py` écarté par le filtre de la l. 62 | 15/12 | corrigée le 22/12 (PR n°174) | Cause et conseil en lignes 2 et 3, statut et code 1 inchangés. |
| Décision « tourne seul » (30/11, 14/12, puis 19/12) | 03/12 | re-décidée le 19/12 (PR n°170, corrigée PR n°171), complétée le 22/12 (PR n°173) | Maintien de la CI planifiée ; non rouverte au relevé du 23/12 à 08:59. |
| Un créneau sans passage ne produit aucune notification : qui le constate, et quand | 14/12 | écrit le 19/12 (PR n°170) et le 22/12 (PR n°173) | Relevé du matin, après 04:40 UTC. |
| Preuve d'alerte : la décision | 07/12 | commitée le 22/12 (PR n°173) | En attente du premier échec réel d'un passage planifié. |
| Dates des deux copies citées dans la décision du 22/12 (« copie du 03/11 », « copie du 22/09 ») | 22/12 | à vérifier | Sans trace au dépôt ; la lecture des notifications y est notée le 03/12 (`JOURNAL.md`, l. 791). |
| Délai d'un déclenchement par l'API | 22/12 | à mesurer | Au prochain créneau sans arrivée avant minuit à Paris. |
| Minutes comptées deux fois dans la durée finale | 10/12 | tranché le 17/12 (PR n°169), hors dépôt à part depuis le 21/12 (PR n°172) | Clos. |
| Rappel remplacé par la relecture des corrections | 01/12 | ouvert | 23/12, à froid : rappel écrit avant toute correction ; la Q5 du domaine 3 sans son effet pour la troisième fois ; `dbt clone`, un scénario juste, un à moitié. |
| Déclencheurs lus de mémoire : la commande peut les signaler | 16/12 | ouvert | En S20 (règle 12). |
| Détection du verrou au libellé du message de DuckDB | 15/12 | ouvert | En S20. |
| Étapes qui lancent une commande : le message de Dagster ne dit que `CalledProcessError` | 23/11 | accepté, avec déclencheur | Inchangé. |
| Capture des journaux de calcul coupée sous Windows | 28/11 | accepté, avec déclencheur | Inchangé. |
| Livraison DVF d'octobre | 12/08 | en attente | Empreintes conformes à chaque passage planifié, la dernière fois le 22/12 à 13:03 (créneau du 22/12). |
| `docs/robustesse.md` dit encore « le passage du lundi » | 01/12 | daté du 11/11 | Réécrit avec la livraison réelle. |
| Seuils p1/p99 par millésime | 16/10 | en attente de la livraison réelle | Inchangé. |
| `constraints.txt` figé sous Windows, `uvloop` sans version sous Linux | S13 | accepté, avec déclencheur | Inchangé. |

## 2026-12-24 - S20-J1 : Les corrections du J6, puis la Q5 autrement
fait : fusion du J6 : 4 min ; corrections du J6 : PR n°176, comprises, J6 à 50 min (46 de séance) et S19 à 222 min ; Q5 du domaine 3, écrite avant d'ouvrir le journal (règle 19), énoncé sous les yeux : qui pose le réglage, ordre et effet justes, les trois réunis pour la première fois ; énoncé nouveau (réglage posé par le seul dbt_project.yml) : juste ; correction sourcée ensuite (dbt : Environment variable configs, Failing fast, build), pages non ouvertes, écarts : aucun, un complément, l'exécution finit en erreur ; relevé à 17:13, heure de Paris : le 23/12 arrivée à 12:48, retard de 7 h 08, succès, le 24/12 arrivée à 12:55, retard de 7 h 15, succès, déclencheur de la décision du 19/12 : aucun ; dates des deux copies retrouvées : celles des copies lues le 16/12, pas des dates de consultation ; les trois faits relus sur les pages de GitHub, écarts : aucun, le lancement manuel étant compris dans les passages qu'on déclenche soi-même ; section 9 lue avant chaque commit ; 19 min.

## 2026-12-25 - S20-J2 : L'étalon mal formé
fait : fusion du J1 : 4 min ; corrections du J1 : PR n°177, comprises ; relevé à 09:21, heure de Paris : le 25/12 pas encore arrivé, le 24/12 déjà lu, déclencheur de la décision du 19/12 : aucun ; étalon mal formé (octets C3 28), base construite, `controler` seul, avant la correction : `DagsterExecutionStepExecutionError` en tête de `STEP_FAILURE`, la cause (`UnicodeDecodeError`, `orchestration.py` l. 74) juste en dessous, fichier non nommé, `failure`, code 1 ; correction de la lecture (l. 74) : seule `UnicodeDecodeError` rattrapée, un `Failure` « etalon illisible : signature_attendue.txt », le texte de l'erreur en métadonnée, l'erreur d'origine chaînée ; relue avant de lancer contre la page de Dagster et les deux `Failure` voisins, écarts : aucun avec les critères, trois avec les voisins (le fichier nommé, le texte de l'erreur en métadonnée, le chaînage `from`) ; rejoué : la description en ligne 1 de `STEP_FAILURE` et de `RUN_FAILURE`, fichier nommé, l'erreur d'origine en dessous, `failure`, code 1 ; étalon rétabli, `controler` seul : 11383 104651625292808720823545, code 0 ; rituel complet avant le commit du correctif : chaîne refaite, signature inchangée ; rien de commité de l'étalon faussé, étalon vide non touché ; séance coupée : de 09:21 à 09:34, puis reprise à 09:37 ; section 9 lue avant chaque commit ; 15 min.

## 2026-12-26 - S20-J3 : La limite du 11/12, puis l'étalon vide
fait : fusion du J2 : 4 min ; corrections du J2 : PR n°178, comprises ; relevé à 09:20, heure de Paris : le 25/12 arrivée à 12:46, retard de 7 h 06, succès, le 26/12 pas encore arrivé, déclencheur de la décision du 19/12 : aucun ; limite du 11/12, sans commit, base de côté, ligne d'essai au-dessus du `with` de `controle.py`, exécutée : « avertissement d'essai » en première ligne de la sortie ; version `12951be`, `controler` seul : « signature illisible : avertissement d'essai », code 1, la limite tombe ; version actuelle : « impossible d'ouvrir » en ligne 1, la cause en ligne 2, le conseil en ligne 3, code 1, elle tient ; base remise, `git status` vide avant la branche ; étalon vide (0 octet), base construite, `controler` seul, avant la correction : « signature modifiee : attendue , obtenue 11383 104651625292808720823545 » en tête de `STEP_FAILURE`, un message qui accuse la signature, `failure`, code 1 ; correction (`orchestration.py`, l. 82-86) : le texte de l'étalon testé après `strip`, avant la comparaison, un `Failure` « etalon vide : signature_attendue.txt », la taille en octets en métadonnée ; relue avant de lancer contre la page de Dagster et les trois `Failure` voisins, écarts : aucun avec les critères, trois avec les voisins, un par voisin (la commande a réussi, c'est l'étalon qui est en défaut ; aucune erreur à chaîner, donc pas de `from` ; l'étalon vérifié avant la comparaison) ; rejoué, code 1 les trois fois : étalon vide et saut de ligne seul, « etalon vide : signature_attendue.txt » ; autre signature (11383 0), « signature modifiee » ; étalon rétabli, `controler` seul : 11383 104651625292808720823545, code 0 ; rituel complet avant le commit du correctif : chaîne refaite, signature inchangée ; rien de commité de l'étalon faussé ; séance coupée : de 09:20 à 09:35, puis reprise à 09:37 ; section 9 lue avant chaque commit ; 18 min.

## 2026-12-28 - S20-J4 : Le domaine 5, puis dbt clone
fait : fusion du J3 : 3 min ; corrections du J3 : aucune ; domaine 5 du guide 1.11 au rythme de l'examen, sans rien ouvert : 8 questions en 12 min, 2 sur 8, justes : 4 et 7, ratées : 1, 2, 3, 5, 6 et 8 ; réécrites à froid, mais parmi les choix restants (règle 19 non tenue) : 3 sur 6, justes : 2, 6 et 8, toujours ratées : 1, 3 et 5 ; correction sourcée en 1.11 (dbt : Data tests, Unit tests, Writing custom generic data tests, build, clone), pages ouvertes, écarts : 1, test unitaire et générique personnalisé inversés ; 3, `unique` placé avant la construction de `stg_orders` ; 5, deux réponses au lieu d'une, les lignes 1 et 2 en trop ; `dbt clone` de mémoire, énoncé nouveau : la commande avec `--state` et `--full-refresh`, le sort des trois relations juste, le pourquoi non écrit ; relevé à 07:55, heure de Paris : le 26/12 arrivée à 12:15, retard de 6 h 35, le 27/12 à 12:25, retard de 6 h 45, succès tous les deux, le 28/12 pas encore arrivé, déclencheur de la décision du 19/12 : aucun ; à reprendre à froid le 30/12 : les six ratées, en questions ouvertes ; séance coupée : de 07:55 à 08:13, de 08:16 à 08:26, puis reprise à 08:31 ; section 9 lue avant le commit ; 36 min.

## 2026-12-29 - S20-J5 : Les déclencheurs, puis le verrou
fait : fusion du J4 : 5 min ; corrections du J4 : aucune ; relevé à 07:06, heure de Paris : le 28/12 arrivée à 14:40, retard de 9 h 00, succès, le 29/12 pas encore arrivé, déclencheur de la décision du 19/12 : aucun ; déclencheurs, PR n°180 : `scripts/lire_passages.ps1` part des créneaux et non plus des passages, signale celui qui n'a rien avant minuit à Paris et lit l'état du workflow ; décision du 19/12 complétée (`docs/architecture.md`) ; prouvé sur les faits : les 02/12, 03/12 et 15/12 signalés, rien d'autre jusqu'au 28/12, les 26 lignes d'avant inchangées, workflow `active`, état désactivé simulé dans la console, workflow non touché ; PR n°180, construction en échec sur la PR, puis sur main après la fusion, courriels reçus à 07:23 et 07:25 : HTTP 500 de l'INSEE au téléchargement du COG, ni livraison DVF ni défaut du script ; verrou, base tenue par une autre session, libellé sous Windows : celui du 15/12, suivi de « File is already open in » et du processus ; correction de `db.py` : après un refus, l'accès demandé est retenté auprès du système, le message de DuckDB n'est plus lu ; rejoué sous Windows : base tenue en écriture, lecture demandée, le conseil des sessions, code 1 ; tenue en lecture, écriture demandée, même conseil, code 1, lecture demandée, la signature, code 0 ; base absente, le conseil du README, code 1 ; base libre, 11383 104651625292808720823545, code 0 ; mêmes conseils sous Linux, sur une copie ; rituel complet avant le commit du correctif : chaîne refaite, signature inchangée ; section 9 lue avant chaque commit ; séance coupée : de 07:06 à 07:36, puis reprise à 07:42 ; 34 min.

## 2026-12-30 - S20-J6 : À froid, la somme, puis clore
fait : fusion du J5 : 4 min ; corrections du J5 : PR n°182, comprises ; à froid, avant d'ouvrir le journal, sans rien ouvrir (règle 19), sept questions ouvertes en 13 min : 4 justes (1, 2, 5 et 8), 2 à moitié (3 et 6), 1 fausse (la Q5 du domaine 3) ; correction sourcée ensuite (dbt : build, Unit tests, store_failures, Failing fast, Environment variable configs), pages non ouvertes, écarts : 3, l'ordre juste, la suite d'un test unitaire en échec non écrite ; 6, `dbt_test__audit` écrit avec un seul souligné, la table restée vide non dite ; Q5 du domaine 3, l'ordre de priorité juste, les deux valeurs inversées, l'effet contredit ; passages par la commande, du 24 au 30/12, relevés à 08:26, heure de Paris : 7 créneaux attendus, 6 arrivés le jour même, tous en succès, le 30/12 pas encore arrivé ; plus long retard : 9 h 00 pour le créneau du 28/12, arrivé à 14:40 ; déclencheur de la décision du 19/12 : aucun ; `scripts/somme_journal.ps1`, écrit de ma main : S17 à 237 min, S18 à 249, S19 à 222, espace finale tolérée, durée illisible signalée ; point de contrôle et constats recoupés avec les PR n°176 à 181 ; bilan horaire « à Semaine 20 », ligne S20 à 176 min ; S21 écrite hors dépôt, envoyée après la vérification ; section 9 lue avant chaque commit ; séance coupée : de 08:12 à 08:38, puis reprise à 08:42 ; 30 min.
Point de contrôle S20 :
| Critère | État | Date et preuve |
|---|---|---|
| Corrections du J6 de la S19 dans le dépôt en ouverture | tenu | 24/12, PR n°176, commit `9c67c67`. J6 à 50 min (46 de séance), S19 à 222 min (3 h 42). |
| Q5 du domaine 3 écrite avant d'ouvrir le journal, scénario d'abord, effet en une phrase | partiel | 24/12, PR n°176 : juste, énoncé sous les yeux, puis juste sur un énoncé nouveau. 30/12, à froid et sans énoncé : l'ordre juste, les valeurs inversées, l'effet contredit. |
| Dates des deux copies citées dans la décision du 22/12 retrouvées | tenu | 24/12, PR n°176, commit `34286bf`. Celles des copies lues le 16/12, pas des dates de consultation. |
| Défauts de l'étalon vus avant d'être corrigés, puis fichier nommé, statut, code 1 et signature inchangés | tenu | Mal formé : 25/12, PR n°177, commit `c2a861a`. Vide : 26/12, PR n°178, commit `5ce0942`. |
| Limite du 11/12 vue tomber sur l'ancienne version, puis tenir sur l'actuelle, sans commit | tenu | 26/12, écrit dans la PR n°178. Version `12951be` : l'avertissement pris pour la cause. Version actuelle : cause et conseil en lignes 2 et 3. |
| Domaine 5 au rythme de l'examen, ratées réécrites sans les choix, puis redites à froid | partiel | 28/12, PR n°179 : 2 sur 8 en 12 min, réécriture parmi les lettres restantes (règle 19 non tenue), 3 sur 6. 30/12, à froid, en questions ouvertes : 4 justes et 2 à moitié sur 6. |
| Moitié de `dbt clone` redite de mémoire | tenu | 28/12, PR n°179. Énoncé nouveau, commande et sort des trois relations justes, le pourquoi non écrit. |
| Déclencheurs signalés par la commande, prouvés sur le 02/12, le 03/12 et le 15/12 | tenu | 29/12, PR n°180, commit `6e78289`. Les trois signalés, rien d'autre jusqu'au 28/12. |
| Verrou reconnu sans le libellé du message | tenu | 29/12, PR n°181, commit `62852a1`. Quatre cas rejoués sous Windows, les mêmes sous Linux sur une copie. |
| Somme du journal en script | tenu | 30/12, PR n°182, commit `2874208`. S18 à 249 min et S19 à 222, comme au bilan, S17 à 237 aussi. |
| Chaque durée comptée à la fin de sa séance, chaque « fait » vérifié contre le dépôt | partiel | Durées justes du J1 au J5. Faits repris le lendemain pour le J1 (PR n°177), le J2 (PR n°178), le J5 (PR n°182) et le J6 (PR n°183). |
| Ligne S20 du bilan horaire à la somme | tenu | 30/12, par le script : J1 23, J2 19, J3 22, J4 39, J5 39 et J6 34 min, soit S20 à 176 min. |
| S21 écrite | tenu | 30/12 : disponibilités et contenu hors dépôt, message envoyé après la vérification. |
Constats en fin de S20 :
| Constat | Date | Statut | Suite |
|---|---|---|---|
| Étalon mal formé et étalon vide | 19/12 | corrigés les 25 et 26/12 (PR n°177 et n°178) | Clos. |
| Limite de la description de `controler` | 11/12 | vue tomber puis tenir le 26/12 (PR n°178) | Clos. |
| Dates des deux copies citées dans la décision du 22/12 | 22/12 | retrouvées le 24/12 (PR n°176) | Clos. |
| Déclencheurs lus de mémoire | 16/12 | signalés par la commande depuis le 29/12 (PR n°180) | Clos. |
| Détection du verrou au libellé du message de DuckDB | 15/12 | reconnu sans le message depuis le 29/12 (PR n°181) | Clos. Un test unitaire à étudier en S21. |
| Somme du journal comptée à la main | 23/12 | en script depuis le 30/12 (PR n°182) | Clos. |
| Rappel remplacé par la relecture des corrections | 01/12 | ouvert | 30/12, à froid : 4 justes et 2 à moitié sur les six ratées du 28/12, la Q5 du domaine 3 fausse. À rejouer en S21 sur une branche jetable. |
| `download_cog` rend l'erreur HTTP brute, sans URL ni geste à faire, alors que `docs/robustesse.md` l'annonce pour l'Insee aussi | 29/12 | ouvert | En S21, correctif et test. Relances automatiques à trancher. |
| Étalon vide : le rituel accuse encore la signature (`etat_depot.ps1`, l. 407) | 26/12 | ouvert | En S21, à reproduire d'abord (règle 14). |
| PR n°180 fusionnée avec son contrôle en échec | 29/12 | relevé | La fusion attend le vert. |
| Preuve d'alerte | 07/12 | en attente | Courriels reçus le 29/12 pour une PR et pour `main`, pas encore pour un passage planifié. |
| Délai d'un déclenchement par l'API | 22/12 | à mesurer | Au prochain créneau sans arrivée avant minuit à Paris. |
| Livraison DVF d'octobre | 12/08 | en attente | Empreintes conformes au dernier passage planifié, le 29/12 à 14:01. |
| `docs/robustesse.md` dit encore « le passage du lundi » | 01/12 | daté du 11/11 | Réécrit avec la livraison réelle. |
| Seuils p1/p99 par millésime | 16/10 | en attente de la livraison réelle | Inchangé. |
| `CalledProcessError` des étapes, journaux de calcul coupés sous Windows, `constraints.txt` figé sous Windows | S13 à S15 | acceptés, avec déclencheur | Inchangés. |

## 2026-12-31 - S21-J1 : Les corrections du J6, puis la Q5 jouée
fait : fusion du J6 : 4 min ; corrections du J6 : PR n°183, comprises ; S20 à 176 min (2 h 56), retrouvée par le script ; Q5 du domaine 3 jouée sur dbt 1.12.4, hors du dépôt, cinq modèles, un seul fil : projet `true` et variable `False`, prédit : valeur retenue `False`, a_casse : ERROR (table absente), b_descendant : SKIP (dépendant de a_casse), c1, c2, c3 : PASS, bilan : PASS= 3  ERROR= 1  SKIP= 1 , vu Done. PASS=3 WARN=0 ERROR=1 SKIP=1 NO-OP=0 REUSED=0 TOTAL=5 ; projet `false` et variable `True`, prédit : valeur retenue `True`, a_casse : ERROR, b_descendant : SKIP, c1, c2, c3 : SKIP, bilan : PASS= 0   ERROR= 1   SKIP= 4, vu Done. PASS=0 WARN=0 ERROR=1 SKIP=4 NO-OP=0 REUSED=0 TOTAL=5 ; l'effet, en une phrase : Ici (montage 2), fail_fast de la variable d'environnement = True l’emporte sur fail_fast = False de dbt_project.yml et, après l’échec du premier modèle, le descendant b est SKIP tandis que les trois indépendants c1, c2 et c3 sont PASS avec False et SKIP avec True. ; passage du 30/12, relevé à 07:40, heure de Paris : arrivé à 13:14, retard de 7 h 34, success, le 31/12 pas encore arrivé ; déclencheur de la décision du 19/12 : aucun ; pages Failing fast et Environment variable configs lues ensuite ; section 9 lue avant chaque commit ; 23 min.

## 2027-01-01 - S21-J2 : Le domaine 5, à neuf
fait : fusion du J1 : 4 min ; corrections du J1 : PR n°184, comprises ; domaine 5 du guide 1.11, six questions neuves, sans rien ouvrir : 1 sur 6 en 16 min, pour 11 au rythme de l'examen, ratées : 1, 2, 3, 5 et 6 ; réécrites en questions ouvertes, sans aucune lettre, avant la correction : 5 conclusions justes sur 5 en 11 min, le pourquoi manque aux 2 et 3 ; correction sourcée en 1.11, pages ouvertes : pages ouvertes ; écarts : 1, `accepted_values` ne filtre pas les NULL, son `NOT IN` ne rend rien dessus ; 2, dbt prend le bloc du projet avant le sien, et seul le nom du bloc compte ; 3, un modèle éphémère n'est jamais construit, et `format: sql` demande une requête dans `rows` ; passage du 31/12, relevé à 08:47, heure de Paris : arrivé à 13:42, retard de 8 h 02 , success, le 01/01 pas encore arrive ; déclencheur de la décision du 19/12 : aucun ; section 9 lue avant chaque commit ; 41 min.