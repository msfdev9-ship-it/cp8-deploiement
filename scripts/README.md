# Scripts de déploiement R-FIL

Lancer les commandes depuis la racine de R-DEP (`~/cp8/cp8-deploiement`). Ces scripts Bash réutilisent `r-fil/compose.yaml`, mais choisissent un nom de projet, un port et un fichier local propres à chaque environnement. Sur l'hôte de validation, l'accès au daemon n'était pas actif dans le shell courant ; les essais ont donc utilisé `sg docker -c 'cd ~/cp8/cp8-deploiement && ./scripts/deploy.sh sit'`. Si Docker est directement accessible dans votre session, lancez la commande sans `sg`.

## Préparation

1. Copier le modèle visé (`r-fil/.env.sit.example`, `.env.uat.example` ou `.env.prod.example`) vers `.env.sit`, `.env.uat` ou `.env.prod`.
2. Compléter localement `DB_PASSWORD` et `DB_ROOT_PASSWORD` avec deux valeurs propres au laboratoire. Ne jamais versionner les fichiers `.env.*`.
3. Vérifier l'exclusion par `git check-ignore -v r-fil/.env.sit r-fil/.env.uat r-fil/.env.prod`.
4. Vérifier que les ports sont libres et que l'instance choisie n'est pas déjà utilisée par une autre personne.

Les modèles publics laissent les mots de passe vides volontairement. Le script impose `HTTP_PORT` et `APP_ENV` pour empêcher qu'une modification locale déplace involontairement une cible.

## Cibles et usage

```bash
./scripts/deploy.sh sit
./scripts/check.sh sit
```

| Cible | Projet Compose | Fichier local | Port |
|---|---|---|---:|
| SIT | `r-fil-sit` | `r-fil/.env.sit` | 8084 |
| UAT | `r-fil-uat` | `r-fil/.env.uat` | 8085 |
| Production simulée | `r-fil-prod` | `r-fil/.env.prod` | 8086 |

`deploy.sh` valide l'argument, les outils, l'accès au daemon, le répertoire, le fichier et la configuration avec `docker compose config --quiet` avant `up -d --build`. Après le démarrage, il appelle `check.sh` jusqu'à 20 fois au maximum, avec 3 secondes entre les tentatives infructueuses. `check.sh` ne démarre ni n'arrête aucun service : il vérifie les services Compose `web` et `db`, puis exige HTTP 200 pour `/` et `/sante.php` et lance les tests nominaux du support 09. Ceux-ci vérifient aussi le contact Martin Claire et le corps de santé attendu ; cela ne constitue pas une couverture exhaustive.

## Codes de sortie

| Code | Signification |
|---:|---|
| 0 | Déploiement et contrôles confirmés (`deploy.sh`) ou contrôles réussis (`check.sh`) |
| 2 | Nombre d'arguments incorrect ou cible inconnue |
| 3 | Fichier de configuration absent/illisible ou configuration Compose refusée |
| 4 | Outil requis (`node` inclus), daemon Docker, suite de tests ou checker indisponible ; construction/démarrage en échec |
| 5 | Service absent, requête/HTTP en échec, test nominal rouge ou contrôles épuisés |
| 6 | Script lancé depuis un répertoire autre que la racine R-DEP |

## Limites et diagnostic

- `set -euo pipefail` aide à détecter des erreurs, mais ne rend pas la construction ou le démarrage atomiques. Une panne opérationnelle ne déclenche aucun nettoyage automatique ; inspecter `docker ps -a`, `docker compose logs` et les volumes avant d'agir.
- Un échec de configuration est refusé avant tout `up`. Les détails de `config` sont masqués pour ne pas afficher les valeurs d'environnement ; diagnostiquez le fichier local sans le publier.
- La boucle borne les tentatives et l'attente entre elles ; `curl` applique des délais par requête (connexion 2 s, transfert 5 s), mais les appels Docker et la durée totale ne sont pas globalement chronométrés.
- Les contrôles HTTP et l'état `running` ne remplacent pas un test métier ni une validation de sécurité. `/` peut répondre 200 sans garantir que le bon jeu de données est servi.
- Aucune commande n'efface conteneur, volume ou fichier de configuration. `down` manuel ne supprime pas un volume, sauf option explicite à ne pas ajouter.

## Sauvegarde WordPress (support 07)

`backup-wp.sh` accepte uniquement `uat` ou `prod`. Avant de l'appeler, démarrez le service `db`, arrêtez le service `wordpress` avec `stop` (ne faites pas `down`) et vérifiez qu'aucun autre écrivain n'agit sur la cible. Le script refuse si WordPress tourne ou si la base ne tourne pas ; il ne change pas l'état des services.

Le mot de passe DB doit être fourni dans la session sans valeur littérale dans l'historique :

```bash
read -r -s -p 'Mot de passe DB local : ' WORDPRESS_DB_PASSWORD
printf '\n'
export WORDPRESS_DB_PASSWORD
./scripts/backup-wp.sh uat
./scripts/backup-wp.sh prod
unset WORDPRESS_DB_PASSWORD
```

Chaque sauvegarde est créée sous `~/cp8/sauvegardes-wp/{uat|prod}/YYYY-MM-DD/` avec `database.sql.gz`, `wordpress.tar.gz` et `TERMINE`. Le script impose `umask 077`, refuse une destination déjà présente, vérifie les archives gzip, la structure tar et la non-vacuité du SQL, puis seulement écrit le marqueur. Une panne peut laisser un dossier partiel sans marqueur ; ne le supprimez pas automatiquement et ne relancez pas sur la même destination.

Code 2 : usage/cible incorrects ; 3 : mot de passe, configuration ou destination refusés ; 4 : outils ou sauvegarde en échec ; 5 : services dans un état incompatible ; 6 : mauvais répertoire. Un marqueur ne prouve ni la restaurabilité applicative ni l'absence d'écritures externes pendant la sauvegarde. Les archives contiennent `wp-config.php` et la base ; elles restent privées, hors dépôt et ne sont jamais versionnées.

## Migration SQL et sauvegarde R-FIL (support 08)

Depuis la racine de R-DEP, `migrate.sh` accepte `apply|backup` et `sit|uat|prod`. Ce lot ne migre que R-FIL SIT ; ne l'exécutez jamais contre WordPress.

```bash
./scripts/migrate.sh apply sit
./scripts/check.sh sit
./scripts/migrate.sh backup sit
```

`apply` exige le service `db`, vérifie la table `contacts` et l'état de `schema_migrations`, refuse une colonne ou une ligne de suivi incohérente, puis crée et contrôle une sauvegarde avant le DDL. Il ajoute `telephone VARCHAR(30) NULL`, inscrit `001_ajout_telephone` après l'ALTER et compare les anciennes données par empreinte stable. Une seconde application renvoie le code 4 avant nouvelle sauvegarde ou DDL. Le contrôle n'est pas un verrou : le laboratoire suppose un seul opérateur et aucune autre écriture DDL pendant l'export ou la migration.

`backup` n'effectue aucun changement SQL. Les deux modes utilisent la configuration privée du projet Compose ciblé ; les mots de passe proviennent du conteneur et ne figurent ni dans les arguments ni dans la crontab. Les archives sont créées sous `~/cp8/sauvegardes-r-fil/{sit|uat|prod}/YYYY-MM-DD_HH-MM-SS/`, hors dépôt, avec le dump `r-fil-<cible>.sql.gz`. Le script impose `umask 077`, des dossiers privés en mode 700, refuse les collisions, vérifie `gzip -t` et conserve tout fichier partiel pour diagnostic.

Ne lancez aucun job de sauvegarde pendant `apply`. La sonde cron temporaire et sa preuve sont décrites dans [crontab.md](../crontab.md) ; elle a été retirée après une vraie échéance. Code 2 : usage/cible invalide ; 3 : configuration ou migration absente ; 4 : état de schéma, destination ou permission refusé ; 5 : Docker, service ou inspection SQL indisponible ; 6 : mauvais répertoire ; 7 : export, migration ou vérification échouée. Une migration partielle n'est pas réparée automatiquement : conservez le dump et diagnostiquez le schéma réel.

## Tests d'intégration HTTP (support 09)

`tests/r-fil.test.js` utilise le lanceur `node --test` sans dépendance npm. Choisissez une cible avec `R_FIL_ENV=sit|uat|prod`; `check.sh` impose `R_FIL_MODE=nominal`, même si le terminal contient un mode dégradé. Le contrôle exige `node`, le fichier de test lisible, les deux services actifs et les deux points HTTP à 200 avant de lancer les assertions métier. Il n'arrête pas les services et ne modifie pas la base.

```bash
R_FIL_ENV=sit R_FIL_MODE=nominal node --test --test-concurrency=1 tests/r-fil.test.js
R_FIL_ENV=sit R_FIL_MODE=db-down node --test --test-concurrency=1 tests/r-fil.test.js
R_FIL_MODE=db-down ./scripts/check.sh sit
```

Le mode dégradé est un scénario manuel, à exécuter seulement après arrêt de `db` en laissant `web` actif. Un résultat vert dans ce mode décrit le contrat HTTP 503 pendant cette panne ; il ne valide jamais une livraison. Les pannes de base ou de schéma ne sont jamais lancées depuis la suite ou depuis `check.sh`.
