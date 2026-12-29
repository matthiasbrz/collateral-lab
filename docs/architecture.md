# Architecture

## Frontiere

Python amene la donnee jusqu'a l'entrepot et garantit qu'elle est complete.
dbt transforme ce qui est deja dans l'entrepot et prouve que le resultat tient.

La ligne de partage est l'entrepot : rien n'y entre par dbt, rien ne s'y
transforme par Python.

## Type d'architecture et principes, état au 26/10/2026

Les neuf principes de Reis & Housley (*Fundamentals of Data Engineering*, ch. 3), chacun
rattaché à une décision datée du projet, ou à la raison pour laquelle il ne s'applique pas.

**Type** : un entrepôt de données local et mono-nœud. Un seul fichier DuckDB sur un poste,
alimenté par lot depuis des CSV (DVF, COG de l'Insee), transformé en SQL déclaratif par dbt,
modélisé en étoile et publié en marts.

**Ce qu'il n'est pas** : ni entrepôt cloud, ni lac de données, ni architecture Lambda ou Kappa,
ni data mesh. Un département, une livraison par semestre, un seul domaine et une seule
personne : à cette échelle, un nœud suffit (la médiane glissante tourne en 0,08 s,
`docs/performance.md`), rien n'arrive en flux, et il n'y a ni domaines ni équipes à fédérer.
C'est un choix à cette échelle, pas une limite (« Renonce, etat au 23/10/2026 »).

| Principe | Décision du projet, ou raison de ne pas s'appliquer | Preuve |
|---|---|---|
| 1. Choisir les composants communs avec soin | Un moteur pour toutes les couches (DuckDB), un outil pour transformer, tester et documenter (dbt Core) ; trois dépendances directes, le téléchargement se contente de la bibliothèque standard | `pyproject.toml` ; dépendances figées le 01/10 ; dbt-utils écarté (« Renonce ») |
| 2. Prévoir la panne | Chaque étape échoue tôt et dit pourquoi ; une livraison ou un schéma qui change arrête la chaîne au lieu de passer | téléchargement atomique (01/09) ; empreintes SHA-256 (05/10) ; `on_schema_change: fail` (17/10) ; passage planifié chaque lundi, contrôle qualité à chaque PR |
| 3. Concevoir pour passer à l'échelle | Ne s'applique pas ici, parce que le périmètre est fixé à un département : l'extension est écartée, le volume ne prouverait rien de plus | « Renonce, etat au 23/10/2026 » ; médiane glissante en 0,08 s |
| 4. L'architecture est du leadership | Ne s'applique pas ici, parce que le projet est mené seul : aucune équipe à guider. Ce qui en tient lieu : chaque décision écrite et datée pour un relecteur | cette page ; les constats datés de `JOURNAL.md` |
| 5. Toujours architecturer | L'architecture se révise quand le projet change, et chaque section dit à quelle date elle est vraie | frontière décidée le 08/09, bascule vers dbt le 21/09 ; péremption du 23/10 (PR n°87) ; `docs/robustesse.md` daté le 26/10 |
| 6. Des systèmes faiblement couplés | Python et dbt ne communiquent que par les tables brutes de l'entrepôt : la frontière ci-dessus | bascule du 21/09 : transformation Python retirée au profit de dbt, ingestion conservée, signature du mart identique avant et après |
| 7. Des décisions réversibles | L'incrémental garde son chemin de retour : un full refresh reconstruit tout | `docs/incremental.md` : incrémental identique au full refresh, 13/13 relations (19/10) ; procédure du README (23/10) |
| 8. La sécurité d'abord | DVF contient des données à caractère personnel : aucune donnée versionnée ni publiée, rien du client | règles 4 et 7, section 5 d'`etat_depot` ; catalogue publié vérifié sans valeur ni chemin (15/09, 03/10) ; CI en `contents: read`, seul le déploiement du catalogue écrit sur Pages |
| 9. Adopter le FinOps | Ne s'applique pas ici, parce que le projet n'a aucun coût variable : base locale, CI d'un dépôt public | entrepôt cloud écarté (« Renonce ») |

## Choix technologiques, état au 07/11/2026

Quatre choix du projet relus avec les critères de Reis & Housley (ch. 4) : celui qui les
justifie, et celui qui les fragilise.

| Choix | Critère qui le justifie | Critère qui le fragilise |
|---|---|---|
| DuckDB en local plutôt qu'un entrepôt cloud | *Location* et coût : sur site, sans coût variable, et un nœud suffit à cette échelle (médiane glissante en 0,08 s, `docs/performance.md`) ; *Speed to Market* : l'entrepôt cloud ne tenait pas avant l'échéance (« Renonce ») | *Total Opportunity Cost of Ownership* : le projet ne montre ni entrepôt cloud, ni sa facturation, ni ses droits d'accès ; *Today Versus the Future* : DuckDB est la brique la plus récente du projet |
| dbt Core plutôt qu'un outil propriétaire | *Build Versus Buy* : adopter du libre plutôt que construire, sans prix d'achat ; *Today Versus the Future* : le cœur reste du SQL, technologie durable, ce qui limite le coût de sortie | Logiciel libre porté par un éditeur (COSS) : le risque est la stratégie de l'éditeur, pas le prix |
| Python et dbt plutôt qu'un seul outil | *Monolith Versus Modular* : modulaire dans le code, chaque outil fait une chose ; la transformation Python a été remplacée par dbt en gardant l'ingestion (21/09) | Monolithique dans l'environnement : un seul venv, des contraintes communes, et une dépendance qui manque arrête toute la chaîne |
| Dagster plutôt qu'Airflow pour l'orchestration, le 07/11 (critères écrits le 06/11, `JOURNAL.md`) | *Interoperability* : Dagster lit le manifeste de dbt et fait de chaque modèle un actif ; *Total Cost of Ownership* : il s'installe dans l'environnement du poste Windows, sans WSL2 ni conteneur | *Today Versus the Future* : Airflow est le plus répandu des deux ; Dagster est porté par un éditeur (COSS), comme dbt Core, et cet éditeur passe chez Prefect (rachat annoncé en juillet 2026 ; nom, licence libre et feuille de route annoncés conservés) |

## Tourne seul : décision du 30/11/2026

- Où : la CI, sur les machines de GitHub (`runs-on: ubuntu-24.04`, `publication.yml`, l. 25).
- Comment : chaque jour à 05:40 à Paris l'hiver, 06:40 l'été (cron `40 4 * * *`, en UTC). Le cron est à la ligne 14 de `publication.yml` (`17 6 * * 1` au 30/11) ; chaque passage part d'une machine neuve, sans données, et lance `scripts/lancer.txt`, téléchargement compris (l. 34).
- Ce qu'elle accepte : un retard de 7 à 9 h les 12, 19 et 26/10 (`JOURNAL.md`, l. 543), puis de 9 h 38 à 13 h 06 les cinq lundis de novembre, 17:04, 17:29, 16:55, 19:19 et 20:23 pour 07:17 (onglet Actions, relevé le 30/11) ; le risque qu'un passage soit abandonné si la charge est assez forte (page schedule de GitHub, consultée le 25/11).
- Ce qui la rouvrirait : un passage planifié arrivé le lendemain de son jour, heure de Paris, soit plus de 18 h 20 de retard l'hiver et 17 h 20 l'été ; ou un passage abandonné. Dans un dépôt public, les passages planifiés se désactivent après 60 jours sans activité du dépôt (même page). Ajouter Dagster, c'est installer `[orchestration]` sous Linux et rouvrir le constat `uvloop`.
- Les faits qui tranchent : sur le poste, la sortie des étapes n'est pas capturée, « No log file available » sur les quatre étapes ouvertes du run `b3c97dd8` du 28/11 (relevé le 30/11) ; en CI, des journaux publics, conservés 90 jours (documentation de GitHub, grille du 27/11) ; la CI n'installe que `.[dev]` (`scripts/lancer.txt`, l. 1 ; `qualite.yml`, l. 27), donc pas de Dagster.
- Rouverte le 03/12 : le passage du 02/12 est arrivé le 03/12 à 05:17, 23 h 37 de retard, au-delà des 18 h 20 de l'hiver ; le créneau du 03/12 est sans passage, ou son passage est arrivé à plus de 24 h, indiscernable (`scripts/lire_passages.ps1`) ; du 04 au 08/12, de 0 h 53 à 11 h 33, tous en succès. Tranchée le 14/12 : maintien, section suivante.

## Tourne seul : décision du 14/12/2026

- La voie : Maintien de la CI planifiée par GitHub Actions, chaque jour à 04:40 UTC, soit 05:40 à Paris l'hiver et 06:40 l'été. Le workflow `publication.yml` lance `scripts/lancer.txt` sur une machine Ubuntu neuve, indépendamment du poste local (`publication.yml`, l. 14, 25 et 34).
- Ce qu'elle accepte : Une heure d'arrivée variable. Du 04 au 13/12, les dix passages sont arrivés le jour prévu, avec des retards de 0 h 53 à 16 h 43, tous en succès (`scripts/lire_passages.ps1`). Le risque d'abandon sous forte charge et la désactivation après 60 jours sans activité du dépôt restent acceptés (documentation GitHub, schedule). La réception effective des alertes d'échec reste à prouver. Une absence de passage ne produit aucune notification de fin d'exécution.
- Ce qui la rouvrirait : Un nouveau créneau sans passage avant minuit, heure de Paris, soit 18 h 20 de retard l'hiver et 17 h 20 l'été. Une désactivation de la planification ou l'absence de notification lors de la preuve d'un échec planifié rouvrirait également la décision.
- Les faits qui tranchent : Le passage du 02/12 est arrivé le lendemain avec 23 h 37 de retard, celui du 03/12 reste indéterminé. Les dix passages suivants ont tenu la journée. Les 12/12 et 13/12, la CI a téléchargé les cinq fichiers et vérifié leurs empreintes. L'API ajouterait un déclencheur externe et un jeton disposant du droit d'écriture sur Actions. Sur le poste, le téléchargement réutilise les fichiers présents (`download.py`, l. 43), la chaîne exige une base neuve (`orchestration.py`, l. 26-27) et la sortie des étapes reste indisponible dans Dagster (`JOURNAL.md`, constat du 28/11). Combiner les deux voies doublerait une partie des traitements sans supprimer les retards de détection de la livraison en CI.
- Mise en place : aucune, la CI tourne ainsi depuis le 01/12 (décision du 30/11) ; reste la preuve d'alerte, en S19.
- Rouverte le 16/12 : le passage du créneau du 15/12 est arrivé le 16/12 à 01:43, 20 h 03 de retard, au-delà des 18 h 20 de l'hiver (`scripts/lire_passages.ps1`). La preuve d'alerte attend la nouvelle décision. Tranchée le 19/12 : maintien de la CI planifiée par GitHub Actions, section suivante.

## Tourne seul : décision du 19/12/2026

- La voie : maintien de la CI planifiée par GitHub Actions. Le cron de `publication.yml` reste à 04:40 UTC sur `main`. La CI peut vérifier les fichiers distants même lorsque le poste est éteint.
- Ce qu'elle accepte : « chaque jour » signifie une arrivée (`created_at`) le jour du créneau, avant minuit à Paris. Les retards admis restent inférieurs à 18 h 20 en hiver et à 17 h 20 en été. Une arrivée le lendemain compte comme un jour manqué, même en cas de succès, car la source n'a pas été vérifiée à temps par ce passage.
- Ce qui la rouvrirait : un nouveau créneau sans arrivée avant minuit à Paris, une désactivation de la planification ou l'absence d'une notification attendue lors de la preuve d'un échec planifié.
- Le créneau sans passage : chaque matin après 04:40 UTC, je lance `scripts/lire_passages.ps1` et compare les dates de créneau attendues depuis mon dernier relevé jusqu'à la veille aux dates affichées. Je note l'heure du contrôle et les dates manquantes. Dès 24 h de retard, l'attribution devient ambiguë. Sans passage créé, aucune notification de fin ne me prévient. Si je saute un relevé, le constat attend le suivant.
- Les faits qui tranchent : du 02 au 18/12, 17 créneaux, 14 arrivées le jour même avec 0 h 53 à 16 h 54 de retard, deux le lendemain (02/12 : 23 h 37, 15/12 : 20 h 03) et le 03/12 indéterminé. Les 16 passages observés ont réussi (`scripts/lire_passages.ps1`, relevé du 18/12). Les retards persistent malgré le cron à la minute 40 (GitHub, schedule, relu le 18/12). Le 18/12, la CI a téléchargé et contrôlé les cinq fichiers (passage n°295). Le poste réutilise les fichiers présents (`download.py`, l. 43), exige une base neuve (`orchestration.py`, l. 26-27) et la sortie des étapes reste indisponible sous Windows (`JOURNAL.md`, constat du 28/11). L'API ajouterait un déclencheur externe et un jeton autorisé à écrire sur Actions, sans gain de ponctualité démontré. Combiner les deux voies répéterait le chargement et la construction sans avancer la vérification distante (décision du 14/12).
- Mise en place : aucune modification technique. Le relevé du lendemain est manuel. La preuve d'alerte devra aussi préciser qui a repéré le créneau absent et à quelle heure.
- Complétée le 22/12 : les passages déclenchés par un `push` sur `main` ont généré le catalogue 70 à 73 s après la fusion des PR n°168, 170 et 171, et environ 2 min 15 s après la n°172 (`scripts/verifier_publication.ps1` : `generated_at` du catalogue publié contre l'heure du commit de fusion). Ces durées montrent que la chaîne peut s'exécuter rapidement après une fusion. Le délai d'un déclenchement par l'API reste à mesurer. Du 02 au 20/12, deux créneaux sur 19 sont arrivés le lendemain (`scripts/lire_passages.ps1`). Au prochain créneau sans arrivée avant minuit à Paris, je rouvre la décision au journal et mesure le délai entre l'appel de l'API et la création du passage avant de choisir de nouveau entre les deux déclencheurs. Le seuil de minuit est conservé.
- Complétée le 29/12 : `scripts/lire_passages.ps1` affiche chaque créneau depuis le 02/12 et signale lui-même celui qui n'a aucune arrivée avant minuit à Paris, ainsi qu'un workflow qui n'est plus `active`. La comparaison des dates à la main n'est plus nécessaire. Une notification manquante se constate toujours dans la boîte mail.

## Preuve d'alerte : décision du 22/12/2026

- La preuve : attendre le premier échec réel d'un passage planifié de `publication.yml` sur `main`, dont la cause est identifiable dans les journaux. Si le passage planifié détecte une nouvelle livraison DVF en premier, un écart d'empreinte fait sortir `collateral.download` en code 1 avant tout chargement. Aucune panne provoquée sur `main`. Une seule cause par déplacement de signature. Une panne provoquée ne se mêle pas à une livraison.
- Ce qui doit arriver : le compte `matthiasbrz`, dernier auteur du cron, doit recevoir une notification d'échec par e-mail et sur GitHub (« On GitHub »), pour le même passage. Relever la date, le numéro du passage, son événement, son commit, son heure de fin, l'heure de réception du courriel et celle de la première observation sur GitHub. Mesurer les deux écarts depuis la fin du passage. Aucun seuil fixé faute de mesure préalable.
- Comment revenir en arrière : aucun montage temporaire à retirer. En cas de livraison, conserver les empreintes de référence, même si le message d'erreur propose de les modifier. Mesurer les effets de la livraison séparément. Après traitement de la cause, vérifier la réussite de la construction et du déploiement lors du prochain passage normal.
- Ce qu'elle accepte : une date de preuve inconnue, un délai de notification encore inconnu et l'absence de notification lorsqu'aucun passage n'est créé. Tant qu'aucun échec planifié n'est survenu, la preuve reste en attente.
- Le créneau sans passage : chaque matin après 04:40 UTC, je lance `scripts/lire_passages.ps1` et compare les dates de créneau attendues depuis mon dernier relevé jusqu'à la veille aux dates affichées. Je consigne qui a repéré le créneau absent, la date et l'heure du constat. Dès 24 h de retard, l'attribution devient ambiguë. Si je saute un relevé, le constat attend le suivant (décision du 19/12).
- Ce qui la rouvrirait : une notification manquante sur l'un des deux canaux lors de la preuve, un changement de destinataire du cron, une désactivation suivie d'une réactivation du workflow ou une modification des réglages de notification. Une notification non observée est consignée avec la date et l'heure du relevé. Une absence de notification confirmée rouvre également la décision du 19/12.
- Les faits qui tranchent : `schedule` tourne sur le dernier commit de la branche par défaut, tandis que `workflow_dispatch` peut viser une autre branche (GitHub, Events that trigger workflows, relu le 24/12). Un lancement manuel notifie son auteur. Un passage planifié notifie le créateur du workflow, puis le dernier autre auteur du cron ou la personne qui l'a réactivé (GitHub, Notifications for workflow runs, relu le 24/12). Le dernier changement du cron date du 01/12, par `matthiasbrz`. Les réglages du 03/12 couvrent les deux canaux, échecs seuls (`JOURNAL.md`, l. 791). L'écart d'empreinte arrête le téléchargement (`empreintes.py`, l. 44-46, `download.py`, l. 155-157), avant le chargement (`scripts/lancer.txt`, l. 2-3).
- Mise en place : décision dans la PR n°173, relue le 22/12 contre les critères retouchés du 16/12 et la décision du 19/12, avant la fusion. Preuve consignée dans sa propre PR au premier échec planifié observable.

## Historique — la transition, 08/09 → 21/09
    reseau                  disque                      entrepot DuckDB
    ------                  ------                      ---------------
    files.data.gouv.fr  --> data/raw/*.csv.gz   -->     main.raw_mutations
    insee.fr            --> data/raw/*.csv      -->     main.dim_commune
                                                             |
                            [ PYTHON ] ................... [ FRONTIERE ] .........
                                                             |
                                                        [ dbt ] dix modeles
                                                             |
                                                        dbt.mart_prix_m2_reference
                
Deux chaines coexistent volontairement pendant la transition, dans deux
schemas distincts. Chaque modele porte est prouve identique a son equivalent
Python par comparaison de signature, pas par relecture.

## Ce qui reste cote Python, etat au 23/10/2026

- telechargement des sources (reseau), atomique depuis le 01/09
- controle d'integrite avant lecture (disque), et version declaree par empreintes SHA-256 depuis le 05/10
- chargement brut dans l'entrepot `sql/00_*.sql` (`raw_mutations`, `raw_communes`, `raw_communes_2024`, `raw_fichiers`)
- controles qui ne sont pas des tests de donnees : signature et comparaison (`collateral.controle`), relations orphelines (`collateral.orphelines`), livraison simulée (`collateral.simulation`)
- tests unitaires du code Python (pytest)

## Ce qui passe sous dbt

- grain, filtres, agregats, publication
- tests de donnees, generiques et singuliers
- documentation et lignes

## Decoupages imposes par la frontiere - prevus le 08/09, faits avant la bascule du 21/09.

- sql/01_dim_commune.sql fait trois choses : charger, filtrer, renommer.
  Il se coupe en un chargement brut (Python) et un modele dim_commune (dbt).
- sql/03 cree deux tables. dbt impose un fichier, une relation : 
  sql_mutations_filtrees et ref_seuils_prix_m2 deviennent deux modules,
  ce qui supprime la duplication actuelle du bloc de filtres.

### 01_dim_commune, coupe du 12/09/2026

Avant : un script, trois responsabilites - lire, filtrer, renommer.

Apres :
- sql/00_raw_communes.sql (Python) : chargement brut du COG, types forces.
  Aucune ligne ecartee, aucune colonne renommee.
- transform/models/staging/dim_commune.sql (dbt) : filtre TYPECOM = 'COM',
  renommage, millesime declare en variable dbt.

Ce que la coupe a rendu visible : le filtre TYPECOM n'est pas une option de
lecture, c'est la definition de ce qu'est une commune. Colle a un read_csv,
il passait pour un detail technique.

Le millesime 2026 reste declare a deux endroits : config.MILLESIME_COG pour
le nom du fichier, var('millesime_cog') pour la colonne. La duplication ne
disparait pas, elle se deplace sur la frontiere - une valeur au lieu d'un
bloc SQL.

## Bascule - faite le 21/09/2026

Condition posee : les neuf modeles portes, chaque signature identique a son
equivalent Python. Prevu en semaine 5, faite en semaine 6 (voir "Etat au 21/09/2026").
Fait : `tests_donnees.py` supprime le 21/09 ; `sql/01` a `sql/08` supprimes le 21/09 ;
dbt-duckdb en dependance d'execution le 01/10. La numerotation ne survit que dans le
prefixe `00_` des scripts d'ingestion.

## Dette de nommage - soldee le 29/09/2026

`stg_mutations_filtrees` dependait d'un modele `int_`, ce qui inversait la
convention dbt - staging, puis intermediaire, puis marts.
Le nom ne pouvait pas changer le 11/09/2026 : il devait correspondre a
`main.stg_mutations_filtrees` pour que `comparer()` fonctionne.
Renommé `int_mutations_filtrees` le 29/09, apres la bascule. Le remplacement
global du meme jour avait aussi reecrit ce paragraphe : texte retabli le 23/10.

## Controle freshness

Age du chargement : mesure. 'charge_le' dit quand l'entrepot a ete reconstruit.
Age du fichier : non mesure. Un fichier telecharge le 15 aout peut avoir ete charge ce matin.
Age du millesime : non mesure, et c'est celui vraiment interessant. Savoir si on tourne sur la derniere livraison 
publiee exige de consulter data.gouv.fr, ce qu'aucun controle de fraicheur ne sait faire.
Depuis le 05/10, la version est declaree : les empreintes de docs/empreintes_attendues.txt font echouer le telechargement
sur toute autre version, et la CI le verifie chaque jour depuis le 01/12 (chaque lundi avant).
Consequence pratique : collateral.load (ex-build.py, renomme le 28/09) recharge les tables brutes a chaque execution, donc
le controle sera vert en permanence.
Il ne se declenchera que dans un seul cas - quelqu'un qui reprend le depot six mois plus tard sans savoir a quoi s'attendre.

## Renonce, etat au 07/11/2026

- Entrepot cloud. Motif d'origine : ne rentre pas avant l'echeance ; la volumetrie tient dans une base locale.
- dbt-utils. Un paquet externe le mois de l'entretien est une variable en trop.
- Extension a d'autres departements. Le volume ne prouverait rien de plus.
- Optimisation du glissant (defauts 2 et 3 ci-dessous) et `--warn-error-options`.

Historique : section ouverte sous le titre "Ecarte d'ici le 10 octobre" ; les snapshots
en sont sortis le 13/10 (`snap_cog_communes`). `dim_commune` ne lit pas encore 
cet historique ; voir `docs/modelisation.md`, "Ecart". L'orchestration en est sortie le 07/11 : Dagster, voir "Choix technologiques".

## Defauts connus des modeles a porter - releves le 17/09/2026

Portage fidele d'abord : la regle 9 interdit qu'un refactoring change le
resultat. Correction apres la bascule (S7), jamais pendant.

| Modele | Defaut | Repere le | Correction |
|---|---|---|---|
| agg_prix_m2_glissant | jointure vers dim_commune sans effet : la colonne selectionnee existe deja | 24/08 | S7 |
| agg_prix_m2_glissant | 'mois - INTERVAL 11 MONTH' force un CAST vers TIMESTAMP sur 468 775 lignes | 01/09 | S7 |
| agg_prix_m2_glissant | sous-requete scalaire pour 'fenetre_complete' : DuckDB ajoute un garde-fou d'unicite | 24/08 | S7 |
| mart_prix_m2_reference | seuil de publication 5 en dur dans le SQL | 27/08 | S7, via '{{ var()}}' |
| ref_seuils_dispersion | 'current_date' rend la table non deterministe | 11/09 | S7 |
| ref_seuils_dispersion | aucun modele ne la consomme | 26/08 | a trancher au J4 |

Statut au 23/10/2026 : jointure vers `dim_commune` absente du modele actuel (le glissant lit l'etoile depuis le 12/10) ;
`INTERVAL` et sous-requete scalaire toujours presents, renonces avec l'optimisation du glissant ; seuil de publication en
`var('seuil_publication')` depuis le 28/09 ; `current_date` retire en portage (aucune fonction instable : controle par le rituel) ;
`ref_seuils_dispersion` gardee comme feuille assumee, decision du 19/09.
Statut au 05/11/2026 : `ref_seuils_dispersion` retiree. Sa raison du 19/09, les seuils cites par le README, avait disparu le 26/09 ; aucun modele ni test ne la lisait, signature du mart inchangee.

## Scripts sans equivalent modele
sql/00_raw_*.sql reste Python - ingestion, par la frontiere du 8 septembre.
sql/01 a sql/08 portes, supprimes le 21/09.
sql/analyses/ (6 fichiers) gardes - ils produisent des rapports, pas des relations. Un script de profilage n'a rien a faire dans un graphe de transformation.
sql/perf/ (6 fichiers) supprimes - dbt ecrit deja le SQL compile de chaque modele dans 'target/compiled', qui est exactement ce que ces copies contenaient. Ils sont perimes depuis le portage.
src/collateral/plan.py, mesure.py, profil.py gardes - outil de diagnostic, pas des transformations.

## Etat au 21/09/2026
Le 21/09/2026, la chaîne Python de transformation a été supprimée après quatre
semaines de fonctionnement en parallèle. Neuf modèles sur dix ont été prouvés
identiques par signature avant suppression ; le dixième n'avait pas d'équivalent. La
signature du mart, 104679694271579681982287, est la même avant et après.
'collateral.build' ne construit plus rien - il charge les sources brutes. Son nom ment
depuis ce matin.

## Figer les dependances directes et transitives
Versions exactes de toutes les dependances, directes et transitives.
Pourquoi pas uniquement les directes ? Risque qu'une version tierce casse dbt en CI, un jour, sans changement. Ce qui n'est pas declare derive.
Genere par : python -m pip freeze --exclude-editable (premiere generation le 01/10/2026, date de la derniere en tete du fichier)
Usage : pip install -e ".[dev]" -c constraints.txt
A regenerer dans le meme commit que tout changement dans pyproject.toml.