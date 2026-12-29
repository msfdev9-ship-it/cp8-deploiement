# Manifeste de déploiement

Date des relevés : 28/12/2026. Les versions mesurées sont celles des conteneurs et images disponibles localement à cette date ; elles ne décrivent pas nécessairement une reconstruction ultérieure.

## Origine et révisions

| Périmètre | Origine | Révision ou emplacement | Preuve et limite |
|---|---|---|---|
| R-FIL source | [MSF-Alexis/cp8-r-fil](https://github.com/MSF-Alexis/cp8-r-fil) | Commit source `012f9636c63ca283e87ad1a05de43a89c00ab676` ; copie de travail `~/cp8/cp8-deploiement/r-fil/` | `git log -1` dans `~/cp8/cp8-r-fil/`. La copie contient les fichiers validés, sans `.git` et sans `.env`. |
| R-PHP et R-WP | [docker/awesome-compose](https://github.com/docker/awesome-compose/tree/2fee7d3e736cd8a6576bdbc8ac8b85508b5f5959) | Commit `2fee7d3e736cd8a6576bdbc8ac8b85508b5f5959` | `git log -1` dans `~/cp8/awesome-compose/`. Le Compose amont n'a pas été modifié. |
| R-NODE | `nginx-nodejs-redis` dans le même dépôt | Même commit `2fee7d3e736cd8a6576bdbc8ac8b85508b5f5959` | Lecture seule des fichiers de déclaration et du verrou ; aucune installation ni exécution. |

## R-FIL — application PHP/SQL

Les mesures d'exécution ci-dessous ont été faites depuis `~/cp8/cp8-deploiement/r-fil/`, le 28/12/2026.

| Composant / catégorie | Origine et version déclarée | Version constatée ou incertitude | Preuve, date et limite |
|---|---|---|---|
| Code applicatif / code | Dépôt `MSF-Alexis/cp8-r-fil`, commit source ci-dessus ; `APP_VERSION=dev` dans le `.env` local | Pied de page HTTP : environnement `dev`, livraison `dev` | `curl -i http://localhost:8080/`. Le code copié n'a pas de métadonnées Git propres ; le SHA désigne le dépôt source, pas l'image. |
| Image applicative | `r-fil-web:dev`, construite par Compose | ID local `sha256:22b8f79458d8432406a3f31c5f21570c68af4beeb01ea8d17cccd1e7cf497984`, plateforme `linux/amd64` ; l'inspection Docker a aussi retourné `r-fil-web@sha256:22b8f79458d8432406a3f31c5f21570c68af4beeb01ea8d17cccd1e7cf497984` dans `RepoDigests` | `docker compose images`, `docker image inspect r-fil-web:dev`, après `docker compose up -d --build`. Image construite localement, non poussée ; ce champ ne prouve pas une publication dans un registre. |
| Image de base / image | `php:8.5-apache` dans `app/Dockerfile` | BuildKit a résolu la référence pendant la construction vers `docker.io/library/php:8.5-apache@sha256:482f5e761acf3dae9115046094165205ec33f6492de9d0f1fc714a634f2b2d5e`. Le tag `php:8.5-apache` n'était pas inspectable comme image locale après la construction. | Sortie de `docker compose up -d --build`, dans `~/cp8/cp8-deploiement/r-fil/`. Le digest atteste la résolution de cette construction, pas une référence épinglée dans le Dockerfile. |
| PHP / runtime | Famille déclarée par `FROM php:8.5-apache` | PHP `8.5.14` CLI, PHP API `20250925` | `docker compose exec web php -v`. Il s'agit du runtime du conteneur, pas d'une version déclarée par le code applicatif. |
| Apache / serveur HTTP | Apache fourni par l'image PHP | Apache `2.4.72 (Debian)` | En-tête `Server` de `curl -i http://localhost:8080/`. |
| `pdo_mysql` / extension | Installée par `docker-php-ext-install pdo_mysql` dans `app/Dockerfile` | Présente ; aucun numéro de version autonome relevé | `docker compose exec web php -m`. La présence du module ne prouve pas seule la connexion à la base. |
| MariaDB / image de base | `mariadb:11.8` dans `compose.yaml` | Serveur `11.8.10-MariaDB-ubu2404`; image locale ID `sha256:2b25eed044d8a905fc485627cd479a424b44561ae5f5a39b63cc3e89edbb20d8`, plateforme `linux/amd64` | `docker compose logs --tail 30 db`, `docker compose images`, `docker image inspect mariadb:11.8`. Tag de branche mutable. |
| MariaDB / client | Client fourni dans le conteneur `db` | Client `15.2` pour Debian GNU/Linux x86_64 | `docker compose exec db mariadb --version`. Ce numéro de client ne mesure pas la version du serveur. |
| MariaDB / serveur | `mariadb:11.8` déclaré | `11.8.10-MariaDB-ubu2404` | Journal de démarrage du serveur : `docker compose logs --tail 30 db`. Le message `ready for connections` confirme sa disponibilité au moment du relevé. |
| Schéma et données / SQL | `db/init/01_schema.sql` et `db/init/02_donnees.sql` | Table `contacts` et dix contacts fictifs observés | Lecture des scripts et `curl -i http://localhost:8080/sante.php` (`200`, `OK contacts=10`). Les scripts d'initialisation MariaDB ne s'appliquent qu'à un volume de base vide. |
| Schéma SIT / SQL | Migration `migrations/001_ajout_telephone.sql` | SIT seulement : `contacts.telephone VARCHAR(30) NULL` et une ligne `001_ajout_telephone` dans `schema_migrations`. `APP_VERSION=dev` reste inchangé ; UAT et production simulée ne sont pas migrées. | `scripts/migrate.sh apply sit` a comparé les dix contacts avant/après (SHA-256 `5c27f31bdd6c90d0ff4603ad5370f62c2cccecfa3718859e8ef9b67e138fd36c`), puis `scripts/check.sh sit` et HTTP ont répondu 200. Relevé du 28/12/2026 ; schéma versionné séparément du code/runtime. |
| Sauvegarde SQL R-FIL | `scripts/migrate.sh backup|apply` | Dumps SIT compressés sous `~/cp8/sauvegardes-r-fil/sit/`, dossiers 700 et fichiers 600 | Sauvegarde pré-migration : `2026-12-28_17-26-29/r-fil-sit.sql.gz` (1 238 octets) ; déclenchement cron réel : `2026-12-28_17-28-02/r-fil-sit.sql.gz` (1 400 octets), contrôlé par `gzip -t`. Archives locales hors dépôt, non publiées. |
| Stockage / service | Volume nommé `db_data` dans Compose | Volume créé : `r-fil_db_data` | `docker volume ls` et `docker volume inspect r-fil_db_data`. L'application dépend de MariaDB ; `depends_on` démarre les services mais ne garantit pas que la base est prête. |

Au premier accès, `/` et `/sante.php` ont tous deux répondu `503` avec `Connection refused` dans le journal applicatif. Le journal MariaDB a ensuite indiqué `ready for connections` ; les requêtes suivantes ont répondu `200`, et la santé a renvoyé `OK contacts=10`. C'est une observation de démarrage, pas une mesure de disponibilité durable.

## R-WP — recette WordPress observée

Mesures effectuées sur `wp-uat` le 28/12/2026. L'instance a été arrêtée après les relevés ; son volume a été conservé.

| Composant / catégorie | Origine et version déclarée | Version constatée ou incertitude | Preuve, date et limite |
|---|---|---|---|
| Image WordPress / image | `wordpress:latest` dans le Compose amont | ID local `sha256:02ef7e6591ddaf2d34d17412c4b2119a49097a125739e59ff4cac4c7866e47e8`, plateforme `linux/amd64`; métadonnée `RepoDigests`: `wordpress@sha256:02ef7e6591ddaf2d34d17412c4b2119a49097a125739e59ff4cac4c7866e47e8` | `docker compose images` et `docker image inspect wordpress:latest`. L'image locale a une date de création du 19/12/2026 ; `latest` reste un tag mutable. |
| WordPress / code | Code fourni par l'image WordPress | `$wp_version = '7.2'` | `docker compose exec wordpress grep -n wp_version /var/www/html/wp-includes/version.php`. Cette ligne identifie le code présent, pas à elle seule l'état des migrations ou la validation fonctionnelle. |
| PHP / runtime | Fourni par `wordpress:latest` | PHP `8.3.38` CLI | `docker compose exec wordpress php -v` et en-tête HTTP `X-Powered-By`. Le tag d'image peut résoudre autrement lors d'un téléchargement ultérieur. |
| Extensions PHP / modules | Fournies par l'image WordPress | `mysqli`, `mysqlnd` et `PDO` présents ; `pdo_mysql` absent de la liste | `docker compose exec wordpress php -m`. WordPress se connecte avec MySQLi dans cette image ; l'absence de `pdo_mysql` n'indique pas ici un échec de son fonctionnement. |
| MariaDB / image de base | `mariadb:11.8` dans le Compose amont | Serveur `11.8.10-MariaDB-ubu2404`; même ID d'image local `sha256:2b25eed044d8a905fc485627cd479a424b44561ae5f5a39b63cc3e89edbb20d8` que R-FIL | `docker compose logs --tail 30 db`, `docker compose images`, `docker image inspect mariadb:11.8`. Le journal contient un avertissement de compatibilité pour `default-authentication-plugin`, mais le serveur a indiqué `ready for connections`. |
| MariaDB / client | Client fourni par le conteneur `db` | Client `15.2` | `docker compose exec db mariadb --version`. Ne prouve pas seul la version du serveur. |
| Stockage / service | Volume `db_data` dans le Compose WordPress | Volume UAT `wp-uat_db_data`, distinct de `r-fil_db_data` | `docker volume inspect wp-uat_db_data`. La base est persistante ; aucun volume WordPress séparé n'est déclaré pour les fichiers de l'application. |

La page UAT installée a répondu `200` après redémarrage. Sa base et son article de recette ont persisté dans `wp-uat_db_data`.

## Annexe R-NODE — déclarations et verrou, sans exécution

Origine : `nginx-nodejs-redis` dans `docker/awesome-compose`, commit `2fee7d3e736cd8a6576bdbc8ac8b85508b5f5959`. Répertoire de lecture : `~/cp8/awesome-compose/nginx-nodejs-redis/`.

| Composant / catégorie | Déclaration | Verrou | Constat et limite |
|---|---|---|---|
| Node.js / image de base | `node:26-alpine` dans `web/Dockerfile` | Sans objet | Image non construite ; version effective et contenu d'Alpine non mesurés. |
| Express / bibliothèque npm | `^4.22.3` dans `web/package.json` | `4.22.3` dans `web/package-lock.json` | Le verrou donne la résolution attendue, pas la preuve d'une installation présente. |
| Client npm `redis` / bibliothèque | `3.1.2` dans `web/package.json` | `3.1.2` dans `web/package-lock.json` | Il s'agit du client npm, pas du serveur Redis. Le numéro majeur ancien invite à une revue planifiée ; il ne prouve ni vulnérabilité ni absence de maintenance. |
| Serveur Redis / image | `redis:alpine` dans `compose.yaml` | Aucun verrou d'image dans ce support | Tag mutable ; service non démarré. |

Preuves : `git log -1`, `cat web/package.json`, `grep -n -A 12 '"node_modules/redis"' web/package-lock.json`, `grep -n -A 12 '"node_modules/express"' web/package-lock.json` et lecture de `compose.yaml` / `web/Dockerfile`. Aucune installation, exécution ou commande d'audit n'a été lancée.

## Références flottantes, cache et force des preuves

- Un tag comme `wordpress:latest`, `php:8.5-apache`, `mariadb:11.8`, `node:26-alpine` ou `redis:alpine` désigne une référence publiée par un registre ; il ne verrouille pas nécessairement le contenu de l'image. Deux résolutions effectuées à un mois d'intervalle peuvent donc obtenir des images différentes si le tag a été déplacé.
- Cela ne signifie pas que chaque redémarrage change l'image : Compose peut réutiliser l'image déjà présente localement, selon la politique de téléchargement et les options utilisées. Une reconstruction ou un téléchargement ultérieur peut en revanche résoudre un autre contenu.
- Le verrou npm fixe les versions résolues de paquets décrites dans `package-lock.json`. Il ne fixe ni les images Docker, ni le système hôte, ni le serveur Redis.
- Un commit Git identifie une révision de code ; un ID d'image identifie une image locale ; un digest identifie un contenu d'image. Ces preuves ne sont pas interchangeables.
- R-FIL a été construit sans publier l'image. Aucun tag ni digest n'a été modifié ou épinglé dans ce lot.

## Support PHP consulté le 28/12/2026

| Branche réellement mesurée | État et échéances au jour de consultation | Conséquence |
|---|---|---|
| PHP 8.5.14 (R-FIL) | PHP 8.5 reçoit le support actif jusqu'au 31/12/2027, puis les correctifs de sécurité jusqu'au 31/12/2029. | La branche reste en support actif ; planifier les mises à jour de correctifs et réévaluer avant le passage en support de sécurité seul. |
| PHP 8.3.38 (R-WP) | Le support actif de PHP 8.3 a pris fin le 31/12/2025 ; les correctifs de sécurité sont annoncés jusqu'au 31/12/2027. | Au 28/12/2026, la branche est en phase de sécurité seulement. Prévoir une montée vers une branche activement supportée ; ce constat ne constitue pas à lui seul une preuve de vulnérabilité. |

Sources consultées le 28/12/2026 : [versions officiellement supportées par PHP](https://www.php.net/supported-versions.php) et [cycle de vie PHP sur endoflife.date](https://endoflife.date/php), cette dernière page indiquant une mise à jour le 20/12/2026. Les échéances peuvent évoluer ; les vérifier à nouveau lors d'une décision de mise à jour.

## Limites et éléments non versionnés

- Le `.env` local de R-FIL est ignoré par Git (`r-fil/.gitignore`) et ne doit pas être ajouté au manifeste ou au journal. Aucun mot de passe ni sortie complète de `docker compose config` n'est conservé dans le dépôt.
- Les versions et identifiants d'images décrivent la machine et les images locales observées le 28/12/2026. Ils ne garantissent pas que les mêmes tags produiront les mêmes images plus tard.
- Aucune image n'a été poussée, aucune dépendance n'a été mise à jour et aucun audit de dépendances n'a été exécuté.

## Veille opérationnelle du 29/12/2026

- PHP R-FIL 8.5.14 reste suivi par le calendrier officiel PHP; aucune mise à jour n'est appliquée aujourd'hui.
- PHP R-WP 8.3 est déjà en période de sécurité seulement; toute modification exige une sauvegarde et une recette.
- Dependabot surveille les Dockerfiles R-FIL, les Compose R-FIL/R-WP et les Actions GitHub.
- Les dépendances Redis/Express restent suivies depuis leurs sources officielles sans vulnérabilité inventée.
