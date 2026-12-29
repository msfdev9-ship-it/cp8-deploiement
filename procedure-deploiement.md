# Procédure manuelle de déploiement et de rejeu de R-FIL

## Objectif, destinataire et périmètre

Cette procédure s'adresse à un collègue qui doit reconstruire l'application de démonstration R-FIL dans un clone jetable de R-DEP, puis vérifier qu'elle lit les dix contacts de sa propre base. Elle s'exécute sur Linux avec Docker Compose ; elle ne décrit ni une mise en production réelle, ni une restauration SQL, ni le retour arrière d'une migration.

Le dépôt principal `~/cp8/cp8-deploiement` et ses fichiers de travail ne sont jamais supprimés. Le rejeu utilise un clone distinct sous `~/cp8/rejeu/cp8-deploiement`, le projet Compose `r-fil-rejeu`, le port hôte 8080 et le volume `r-fil-rejeu_db_data`.

## Préconditions et cibles

- Docker Engine, Docker Compose, Git et `curl` sont disponibles ; l'utilisateur peut interroger le daemon Docker.
- Accès réseau à GitHub et au registre Docker lors du premier clone ou téléchargement.
- Le dépôt principal est propre et contient `r-fil/`, `.env.example`, `.gitignore` et `manifeste-deploiement.md`.
- Les services de référence sont arrêtés avant d'utiliser le port 8080. Aucun autre programme ne doit écouter sur ce port.
- Les données de référence à conserver sont dans `r-fil_db_data`; le volume WordPress `wp-uat_db_data` est hors du rejeu et ne doit pas être touché.
- Le clone jetable ne doit contenir aucun travail unique. Une configuration `.env` est propre à une copie et n'est jamais recopiée, publiée ou inscrite dans Git.

| Cible | Chemin / nom | Données | Action permise |
|---|---|---|---|
| Dépôt de travail principal | `~/cp8/cp8-deploiement` | Sources et documents faisant référence | Conserver ; ne jamais supprimer |
| Clone jetable | `~/cp8/rejeu/cp8-deploiement` | Copie du commit publié de R-DEP | Supprimer uniquement après vérification du chemin et de l'absence de travail unique |
| Projet de rejeu | `r-fil-rejeu` | Conteneurs et réseau de test | Arrêter ou supprimer les conteneurs avec Compose |
| Base du rejeu | `r-fil-rejeu_db_data` | Contacts créés au premier démarrage | Conserver ; ne jamais utiliser `down -v` |
| Base de référence | `r-fil_db_data` | Données de R-FIL principal | Conserver ; ne jamais utiliser `down -v` |

## 1. Contrôler le dépôt principal et relever la révision

Répertoire de départ : `~/cp8/cp8-deploiement`.

```bash
cd ~/cp8/cp8-deploiement
pwd
git status
git log -1 --format=%H
ls -la r-fil
cat manifeste-deploiement.md
docker ps
docker volume ls
```

Résultat attendu : le dépôt est propre, le code et le manifeste existent, aucun service du parcours ne tourne, et les volumes de référence sont conservés. Notez le SHA complet affiché par `git log -1 --format=%H` ; ne le remplacez pas par un SHA mémorisé ou supposé.

Arrêtez-vous si le dépôt est modifié, si un service occupe le port prévu, ou si une cible temporaire existe déjà et n'a pas été identifiée. Ne supprimez aucun volume pour résoudre un doute.

## 2. Vérifier que les cibles temporaires sont absentes

Répertoire de départ : `~/cp8`.

```bash
cd ~/cp8
ls -ld rejeu
ls -l r-fil-lot5.env.prive
```

Au premier passage, ces commandes indiquent que `rejeu/` et `r-fil-lot5.env.prive` n'existent pas. Si l'une existe déjà, arrêtez-vous et faites identifier son contenu ; ne l'écrasez pas. Vérifiez aussi que le volume `r-fil-rejeu_db_data` n'existe pas :

```bash
docker volume ls
```

S'il est déjà présent, ne le réutilisez pas comme preuve d'une initialisation neuve et ne le supprimez pas sans décision du formateur.

## 3. Faire un premier clone jetable puis le supprimer

Cette étape démontre que la référence publiée est clonable avant le rejeu. Remplacez uniquement `VOTRE_IDENTIFIANT_GITHUB` par l'identifiant GitHub qui héberge R-DEP.

Répertoire de départ : `~/cp8`.

```bash
cd ~/cp8
mkdir rejeu
cd rejeu
git clone https://github.com/VOTRE_IDENTIFIANT_GITHUB/cp8-deploiement.git cp8-deploiement
cd cp8-deploiement
git log -1 --format=%H
git status
ls -la
```

Résultat attendu : le clone est propre et son SHA complet correspond à la révision relevée à l'étape 1. Le clone ne contient pas `r-fil/.env`, car ce fichier personnel est ignoré.

Avant suppression, vérifiez une dernière fois la cible :

```bash
cd ~/cp8/rejeu
pwd
ls -la cp8-deploiement
```

Ne poursuivez que si `pwd` affiche exactement `/home/<utilisateur>/cp8/rejeu` et si `cp8-deploiement` est bien le clone jetable sans travail unique. La suppression ne concerne que ce chemin :

```bash
rm -rf -- ~/cp8/rejeu/cp8-deploiement
ls -la ~/cp8/rejeu
```

Résultat attendu : `rejeu/` est vide. Ne supprimez jamais `~/cp8/cp8-deploiement`, le clone source `~/cp8/cp8-r-fil`, ni aucun volume Docker.

## 4. Recréer le clone depuis le répertoire vide

Répertoire de départ : `~/cp8/rejeu`.

```bash
cd ~/cp8/rejeu
git clone https://github.com/VOTRE_IDENTIFIANT_GITHUB/cp8-deploiement.git cp8-deploiement
cd cp8-deploiement
git log -1 --format=%H
git status
ls -la r-fil
```

Résultat attendu : le SHA correspond à la révision de l'étape 1, l'arbre est propre, et les fichiers `.env.example`, `.gitignore`, `compose.yaml`, `app/` et `db/` sont présents. Si le SHA diffère, arrêtez-vous et identifiez le commit avant de construire.

## 5. Recréer une configuration locale, sans réutiliser de secret

Répertoire de départ : `~/cp8/rejeu/cp8-deploiement/r-fil`.

```bash
cd ~/cp8/rejeu/cp8-deploiement/r-fil
cp .env.example .env
```

Éditez uniquement le fichier local `.env`. Conservez les valeurs d'exercice : `HTTP_PORT=8080`, `APP_ENV=sit`, `APP_VERSION=dev`, `DB_NAME=annuaire` et `DB_USER=annuaire_app`. Définissez `DB_PASSWORD` et `DB_ROOT_PASSWORD` avec deux valeurs fictives, distinctes, réservées à ce laboratoire et jamais réutilisées. Ne les mettez ni dans le journal, ni dans une capture, ni dans une commande affichée.

Depuis la racine du clone, vérifiez l'exclusion :

```bash
cd ~/cp8/rejeu/cp8-deploiement
git check-ignore -v r-fil/.env
```

Résultat attendu : la règle de `r-fil/.gitignore` ignore `r-fil/.env`. Si aucune règle n'est affichée, ne faites aucun ajout Git et arrêtez-vous pour corriger l'exclusion.

## 6. Valider, puis démarrer le projet isolé

Répertoire de départ : `~/cp8/rejeu/cp8-deploiement/r-fil`.

```bash
cd ~/cp8/rejeu/cp8-deploiement/r-fil
docker compose -p r-fil-rejeu config --quiet
echo $?
```

Résultat attendu : aucun affichage de configuration et code de sortie 0. Si la commande échoue, corrigez le `.env` local ; ne lancez pas le projet. Si elle réussit alors que `.env` est absent, arrêtez-vous : des variables du terminal peuvent masquer l'oubli.

Vérifiez ensuite le port avant d'agir :

```bash
ss -ltnp
docker ps
```

Le port hôte 8080 doit être libre. Vérifiez aussi dans `docker volume ls` que `r-fil-rejeu_db_data` n'existe pas déjà. Si le port est occupé ou si le volume existe, n'arrêtez pas arbitrairement un autre service et ne supprimez pas le volume : identifiez la cible avec le formateur.

Lancez alors le seul projet de rejeu :

```bash
docker compose -p r-fil-rejeu up -d --build
docker compose -p r-fil-rejeu ps
docker compose -p r-fil-rejeu logs --tail 30
```

Résultat attendu : services `web` et `db` démarrés, publication du port 8080 et volume propre `r-fil-rejeu_db_data`. Au premier démarrage, MariaDB peut ne pas être prête immédiatement. Si `/` ou `/sante.php` renvoie `503`, lisez les journaux du projet, attendez que la base indique qu'elle est prête, puis relancez manuellement les requêtes. N'écrivez pas de boucle d'attente et ne réinitialisez pas la base.

## 7. Vérifier le résultat métier

Répertoire de départ : n'importe quel répertoire Linux.

```bash
curl -i http://localhost:8080/
curl -i http://localhost:8080/sante.php
curl -i 'http://localhost:8080/recherche.php?q=Mar'
```

Résultats attendus après disponibilité de la base :

- `/` répond `HTTP/1.1 200 OK` et affiche dix contacts lus depuis MariaDB ;
- `/sante.php` répond `HTTP/1.1 200 OK` avec `OK contacts=10` ;
- la recherche `Mar` retourne un seul contact : Martin Claire.

Depuis le dossier `r-fil/` du clone, confirmez les conteneurs et le volume :

```bash
cd ~/cp8/rejeu/cp8-deploiement/r-fil
docker compose -p r-fil-rejeu ps
docker volume inspect r-fil-rejeu_db_data
```

Notez dans le journal principal la date, le commit réellement observé, le chemin, le nom de projet, les statuts HTTP et les résultats métier. Ne copiez aucun secret. La base du rejeu doit être distincte de `r-fil_db_data`.

## 8. Arrêter, relancer et revenir à la référence

Depuis `~/cp8/rejeu/cp8-deploiement/r-fil` :

```bash
docker compose -p r-fil-rejeu stop
docker compose -p r-fil-rejeu ps -a
docker compose -p r-fil-rejeu start
docker compose -p r-fil-rejeu ps
curl -i http://localhost:8080/sante.php
```

Résultat attendu : les conteneurs arrêtés sont visibles après `stop`, puis redémarrent avec `start`. La santé doit de nouveau renvoyer `OK contacts=10`.

Abandonnez ensuite le rejeu sans supprimer sa base :

```bash
docker compose -p r-fil-rejeu down
docker volume inspect r-fil-rejeu_db_data
```

`down` supprime les conteneurs et le réseau, mais conserve le volume. Il ne démontre pas une restauration SQL ou un rollback de migration.

Revenez au dépôt principal et vérifiez sa configuration avant de le relancer :

```bash
cd ~/cp8/cp8-deploiement/r-fil
docker compose config --quiet
docker compose up -d --build
docker compose ps
curl -i http://localhost:8080/sante.php
```

Résultat attendu : la référence retrouve `OK contacts=10` depuis `r-fil_db_data`. Une différence entre l'instance et la référence est un motif d'arrêt et de diagnostic, pas une raison de supprimer un volume.

Quand la vérification est terminée, arrêtez la référence sans supprimer sa base :

```bash
docker compose down
docker ps
docker compose ls
docker volume inspect r-fil_db_data r-fil-rejeu_db_data
```

Résultat attendu : aucun service du parcours actif ; les volumes de référence et de rejeu existent encore. Le clone de rejeu peut rester local et arrêté ; il n'est pas à publier.

## Erreurs fréquentes et limites

| Symptôme | Statut du relevé | Cause possible | Contrôle et conduite à tenir |
|---|---|---|---|
| `config --quiet` échoue avec une variable DB absente | Observé en retirant temporairement le `.env` de référence | `.env` absent ou incomplet | Vérifiez le répertoire, recopiez `.env.example`, contrôlez sans imprimer la configuration. |
| Première requête en `503` | Observé au premier démarrage de R-FIL et du rejeu | MariaDB n'est pas encore prête | `docker compose -p r-fil-rejeu logs --tail 30`; attendez `ready for connections`, puis réessayez manuellement. |
| Clone impossible | Anticipé | Mauvais répertoire ou destination non vide | `pwd`, `ls -la`; n'écrasez aucune cible existante. |
| `config --quiet` réussit alors que `.env` a été déplacé | Anticipé | Variables héritées du terminal | Le test d'oubli est invalide ; informez le formateur et ne démarrez pas. |
| Port 8080 déjà pris | Anticipé | Référence ou autre service actif | `ss -ltnp`, `docker ps`; identifiez le propriétaire avant toute action. |
| Anciennes données visibles | Anticipé | Mauvais projet ou volume de rejeu déjà initialisé | Comparez `docker ps`, le nom `r-fil-rejeu` et `docker volume ls`; ne supprimez pas de volume. |
| `start` ne recrée rien après `down` | Anticipé | `down` a supprimé les conteneurs | Recréez-les avec `up -d --build`. |
| Modification du code sans effet | Anticipé | L'image contient le code copié à la construction | Rejouez `up -d --build` dans le projet ciblé. |
| `.env` proposé au commit | Anticipé | Fichier d'exclusion absent ou ajout forcé | `git check-ignore -v r-fil/.env` et `git diff --cached --name-only`; retirez-le avant publication. |

Le retour arrière de cette procédure signifie uniquement abandonner le clone et les conteneurs de rejeu, puis revenir à la copie et à la base de référence intactes. Aucune sauvegarde/restauration de base, migration ou restauration de schéma n'est réalisée. Les données sont fictives ; la production n'est pas visée.

## Mode automatisé du support 06 — environnements R-FIL isolés

Cette procédure est distincte du rejeu manuel précédent : elle travaille dans le dépôt R-DEP principal et n'utilise ni le projet `r-fil-rejeu`, ni le port 8080, ni le volume `r-fil_db_data`. Les cibles ont leurs propres noms Compose, ports et volumes. La production reste une simulation locale.

| Cible | Projet Compose | Fichier local ignoré par Git | Port hôte |
|---|---|---|---:|
| SIT | `r-fil-sit` | `r-fil/.env.sit` | 8084 |
| UAT | `r-fil-uat` | `r-fil/.env.uat` | 8085 |
| Production simulée | `r-fil-prod` | `r-fil/.env.prod` | 8086 |

Depuis `~/cp8/cp8-deploiement`, copiez uniquement le modèle de la cible à tester et complétez ses deux mots de passe localement avec des valeurs fictives et distinctes :

```bash
cp r-fil/.env.sit.example r-fil/.env.sit
```

Pour contrôler l'exclusion sans afficher le contenu, lancez `git check-ignore -v r-fil/.env.sit`. Vérifiez que le port de la cible est libre et que le projet/volume n'appartient pas à un autre exercice. Ne réutilisez pas le `.env` de référence ; le script choisit explicitement le fichier et impose son port et son nom d'environnement.

Déployer SIT, puis vérifier le résultat métier :

```bash
./scripts/deploy.sh sit
./scripts/check.sh sit
curl -i http://127.0.0.1:8084/
curl -i http://127.0.0.1:8084/sante.php
curl -i 'http://127.0.0.1:8084/recherche.php?q=Mar'
```

`deploy.sh` valide la configuration avant `up`, puis effectue au plus 20 contrôles avec 3 secondes entre essais. `check.sh` ne déploie rien : il exige `web` et `db` en état `running`, puis HTTP 200 sur `/` et `/sante.php`. Le contrôle HTTP confirme la disponibilité, pas le contenu métier ; vérifiez séparément les dix contacts et Martin Claire.

Pour démontrer les refus, testez depuis la racine `./scripts/deploy.sh` (code 2) et préparez une configuration UAT incomplète en copiant son modèle sans renseigner les mots de passe :

```bash
cp r-fil/.env.uat.example r-fil/.env.uat
./scripts/deploy.sh uat
```

Le déploiement UAT doit alors rendre le code 3 avant toute création ou démarrage de ressource. Confirmez avec `docker ps -a` et `docker volume ls`. Une panne survenant pendant `up` n'est pas atomique : les scripts laissent les ressources en place pour diagnostic et ne suppriment jamais de volume.

Pour arrêter uniquement SIT après les vérifications :

```bash
docker compose -p r-fil-sit --env-file r-fil/.env.sit -f r-fil/compose.yaml down
docker volume inspect r-fil-sit_db_data
```

N'utilisez pas `down -v`. Ne démarrez pas UAT ou production simulée sans configuration locale complète, vérification de leurs ports et validation du formateur.

## Support 08 — migration et sauvegarde planifiée de R-FIL SIT

Cette procédure vise uniquement le projet `r-fil-sit`, son port 8084 et son volume DB `r-fil-sit_db_data`. Les projets WordPress, UAT et production simulée ne sont pas concernés. Le lot suppose un seul opérateur et aucune écriture concurrente pendant l'export ou le DDL.

Depuis la racine de R-DEP, vérifiez que la configuration SIT est ignorée par Git, puis déployez et relevez l'état initial avant toute migration :

```bash
git check-ignore -v r-fil/.env.sit
./scripts/deploy.sh sit
./scripts/check.sh sit
curl -i http://127.0.0.1:8084/
```

L'état attendu avant le premier passage est dix contacts, sans colonne `telephone` et sans entrée `001_ajout_telephone`. Si les données, la colonne ou le registre ne correspondent pas, arrêtez-vous : ne réinitialisez pas le volume et ne modifiez pas `db/init/`.

Appliquez ensuite une seule fois la migration versionnée. Le script contrôle les états réels, sauvegarde avant le DDL, ajoute `telephone VARCHAR(30) NULL`, inscrit le numéro de migration après l'ALTER et compare les valeurs d'origine :

```bash
./scripts/migrate.sh apply sit
./scripts/check.sh sit
curl -i http://127.0.0.1:8084/
```

Un second `apply sit` est attendu en refus code 4, avant une nouvelle sauvegarde ou une instruction DDL. Une colonne sans entrée de suivi, ou l'inverse, est une dérive à examiner ; ne supprimez pas de ligne de registre et ne relancez pas le SQL pour masquer l'écart. Le script ne remplit pas de numéros de téléphone et ne change pas `APP_VERSION`.

Pour une sauvegarde hors migration, exécutez `./scripts/migrate.sh backup sit`. Avant `apply`, retirez ou suspendez toute tâche planifiée qui pourrait sauvegarder simultanément. Les dumps datés restent sous `~/cp8/sauvegardes-r-fil/sit/`, hors dépôt et privés ; conservez-les pour diagnostic ou restauration encadrée. Aucun retour arrière destructif n'est demandé.

La crontab, ses préconditions, la preuve de l'échéance réelle et le retrait de la sonde temporaire sont décrits dans [crontab.md](./crontab.md). Utilisez la crontab de l'utilisateur, conservez ses autres lignes et n'ajoutez jamais `sudo` à la tâche. Sur Linux avec Docker inaccessible dans le shell courant, le laboratoire peut nécessiter un appel explicite avec `sg docker`, documenté pour cette machine. WSL n'est pas utilisé ici : ne lancez pas `wsl --shutdown`.

Après les vérifications, retirez seulement la sonde du lot 8, vérifiez la crontab restante, puis arrêtez SIT sans supprimer son volume :

```bash
HTTP_PORT=8084 APP_ENV=sit docker compose -p r-fil-sit \
  --env-file r-fil/.env.sit -f r-fil/compose.yaml down
docker volume ls
```

N'ajoutez pas `-v`. La colonne, le registre, le volume et les sauvegardes restent en place pour la suite du parcours.

## Support 09 — tests d'intégration et pannes contrôlées

Le périmètre reste `r-fil-sit` sur le port 8084. Vérifiez que la base est migrée, que `ville` et `telephone` sont présentes, que dix contacts sont conservés, que `001_ajout_telephone` est suivi et que la sonde cron du support 08 a été retirée. Les tests ne lancent ni Docker ni SQL. Ne les exécutez pas sur WordPress ou avec des données réelles.

Node.js doit fournir `node --test`, `fetch` et `AbortSignal.timeout`. La séance a utilisé Node 24.19.0 (branche LTS), sans `npm install`. Créez le répertoire de test seulement s'il est absent ; les copies de `check.sh`, de son README et de cette procédure sont conservées hors dépôt avant modification.

Avec SIT démarré et disponible, exécutez d'abord le nominal :

```bash
R_FIL_ENV=sit R_FIL_MODE=nominal node --test --test-concurrency=1 tests/r-fil.test.js
```

Il attend HTTP 200 sur `/`, le contact `claire.martin@example.com`, puis HTTP 200 et `OK contacts=10` sur `/sante.php`. Chaque appel utilise une redirection manuelle et un délai de 5 secondes. Laissez les assertions inchangées pendant les incidents.

Pour le contrat de dépendance arrêtée, définissez `cfil` comme dans le PDF, puis arrêtez uniquement `db` :

```bash
cfil stop db
R_FIL_ENV=sit R_FIL_MODE=nominal node --test --test-concurrency=1 tests/r-fil.test.js
R_FIL_ENV=sit R_FIL_MODE=db-down node --test --test-concurrency=1 tests/r-fil.test.js
cfil start db
./scripts/deploy.sh sit
R_FIL_ENV=sit R_FIL_MODE=nominal node --test --test-concurrency=1 tests/r-fil.test.js
```

Le nominal doit être rouge puis redevenir vert ; `db-down` est vert seulement s'il reçoit deux réponses HTTP 503 contrôlées. Ce vert ne valide pas le fonctionnement nominal.

Pour la panne de schéma, exportez d'abord la base avec `./scripts/migrate.sh backup sit`. Vérifiez que `contacts_lot9_secours` et `contacts_lot9_incomplete` sont absentes, copiez la table entière avec `CREATE TABLE ... LIKE` puis `INSERT ... SELECT`, et comparez effectifs et valeurs avec `<=>`. N'exécutez pas le DDL destructif si l'export, les effectifs ou la comparaison échouent :

```sql
ALTER TABLE contacts DROP COLUMN ville;
```

La page doit répondre 503 et le nominal échouer ; `/sante.php` peut néanmoins rester à 200 car son `COUNT(*)` ne lit pas `ville`. Après observation, vérifiez que `contacts_lot9_incomplete` est libre, renommez-la selon le bloc du support en conservant la copie complète comme `contacts`, puis relancez le nominal. Conservez la table incomplète comme trace de l'expérience ; ne supprimez ni le volume, ni `telephone`, ni le suivi de migration.

Enfin, `check.sh` exige Node et le fichier de test, vérifie d'abord les services et HTTP, puis exécute le mode nominal en imposant `R_FIL_MODE=nominal`. Un échec des tests rend le contrôle non nul ; le message de succès n'est imprimé qu'après leur réussite. Il reste non destructif. Arrêtez uniquement SIT avec `cfil down`, sans `-v`, après rétablissement complet de la table.

## Support 14 — transmission de la procédure

Une bonne procédure dit où se placer, quoi faire, quel résultat attendre et quand s'arrêter. Pour le rejeu dirigé par un formateur:

1. Préparer un clone propre sous `~/cp8/rejeu/cp8-deploiement`.
2. Utiliser uniquement le projet `r-fil-rejeu`, le port 8080 et `r-fil-rejeu_db_data`.
3. Ne donner aucune aide orale pendant le premier rejet; écrire les questions dans `journal-incomprehensions.md`.
4. Classer chaque incompréhension comme prérequis, étape implicite, résultat attendu, ambiguïté, vocabulaire ou chemin.
5. Corriger uniquement les défauts observés dans la procédure publiée.
6. Refaire le rejeu depuis la version fusionnée sur une salle blanche remise à zéro.

La vérification finale comprend le code HTTP, les dix contacts, le point de santé et la recherche `Mar`. Le retour arrière arrête les conteneurs de rejeu et conserve son volume. Il ne restaure pas une base ni une migration. Le deuxième rejeu doit aboutir sans question orale.
