# Journal de la séance Docker 01

Date : 28/12/2026

Adresse de R-PHP : https://github.com/docker/awesome-compose

Révision étudiée : `2fee7d3e736cd8a6576bdbc8ac8b85508b5f5959`

## Repérage et démarrage

- Répertoire : `/home/alex`
- Commande : `ls ~/cp8`
- Rôle : vérifier l'état initial du dossier de travail.
- Observation : `ls` a signalé que `/home/alex/cp8` n'existe pas, avec le code de sortie 2.

- Répertoire : `/home/alex`
- Commande : `docker compose version`
- Rôle : vérifier la disponibilité de Docker Compose.
- Observation : Docker Compose `v5.8.1` est installé et la commande a réussi avec le code 0.

- Répertoire : `/home/alex`
- Commande : `curl --version`
- Rôle : vérifier la disponibilité de curl.
- Observation : curl `8.20.0` est installé et la commande a réussi avec le code 0.

- Répertoire : `/home/alex`
- Commande : `git --version`
- Rôle : vérifier la disponibilité de Git.
- Observation : Git `2.55.0` est installé.

- Répertoire : `/home/alex`
- Commande : `mkdir cp8 && cd ~/cp8 && pwd`
- Rôle : créer le dossier de travail Linux et confirmer son chemin absolu.
- Observation : le chemin affiché est `/home/alex/cp8`.

- Répertoire : `/home/alex/cp8`
- Commande : `git clone https://github.com/docker/awesome-compose.git`
- Rôle : récupérer une copie locale de R-PHP.
- Observation : le dépôt a été cloné dans `/home/alex/cp8/awesome-compose`.

- Répertoire : `/home/alex/cp8/awesome-compose`
- Commande : `git checkout 2fee7d3e736cd8a6576bdbc8ac8b85508b5f5959`
- Rôle : fixer exactement la révision étudiée.
- Observation : Git a placé `HEAD` en état détaché sur `2fee7d3`.

- Répertoire : `/home/alex/cp8/awesome-compose`
- Commande : `git status`
- Rôle : vérifier l'état du dépôt.
- Observation : `HEAD` est détachée sur `2fee7d3` et l'arbre de travail est propre.

- Répertoire : `/home/alex/cp8/awesome-compose`
- Commande : `git log -n 3 --oneline`
- Rôle : confirmer l'identité du premier commit courant.
- Observation : la première entrée est `2fee7d3 Bump vulnerable and EOL stacks, fix broken samples (#852)`.

## Lecture des fichiers

1. `compose.yaml` décrit le service `web`, ses instructions de construction, sa publication de port et son montage. `app/Dockerfile` construit l'image avec ses étapes. `app/index.php` produit le contenu affiché par Apache.
2. La base déclarée est `php:8.5-apache`.
3. Compose demande la construction de l'étape `builder` grâce à `target: builder`. L'étape `dev-envs` est une deuxième étape nommée mais n'est pas utilisée par ce Compose.
4. Le dossier hôte `./app` est monté dans `/var/www/html/` du conteneur. Il contient notamment `Dockerfile` et `index.php`.

- Répertoire : `/home/alex/cp8/awesome-compose/apache-php`
- Commande : `docker compose up -d`
- Rôle : construire et démarrer le service en arrière-plan.
- Observation : l'image `php:8.5-apache` a été téléchargée, l'image locale a été construite, puis le réseau et le conteneur ont démarré.

- Répertoire : `/home/alex/cp8/awesome-compose/apache-php`
- Commande : `docker compose ps`
- Rôle : vérifier que le service est démarré.
- Observation : `apache-php-web-1` est `Up` et publie `0.0.0.0:80->80/tcp`.

- Répertoire : `/home/alex/cp8/awesome-compose/apache-php`
- Commande : `docker compose logs --tail=50`
- Rôle : lire les messages de démarrage d'Apache.
- Observation : Apache 2.4.72 avec PHP 8.5.14 indique qu'il reprend en mode foreground.

- Répertoire : `/home/alex`
- Commande : `curl -i http://localhost`
- Rôle : vérifier la réponse HTTP de la racine.
- Observation : la réponse commence par `HTTP/1.1 200 OK`, contient `X-Powered-By: PHP/8.5.14` et le corps `<h1>Hello World!</h1>` ; curl a renvoyé 0.

- Répertoire : `/home/alex`
- Commande : `curl -i http://localhost/inexistant.php`
- Rôle : vérifier le comportement sur une ressource absente.
- Observation : la réponse commence par `HTTP/1.1 404 Not Found` ; curl a malgré tout renvoyé 0, car la requête HTTP a réussi même si la ressource est absente.

- Répertoire : `/home/alex`
- Commande : `curl -i http://localhost/Dockerfile`
- Rôle : vérifier si un fichier de support est servi publiquement.
- Observation : `HTTP/1.1 200 OK` et le contenu du Dockerfile ont été renvoyés. Ce comportement est déconseillé pour une application réelle : les fichiers montés dans la racine web peuvent devenir accessibles publiquement.

- Répertoire : `/home/alex/cp8/awesome-compose/apache-php`
- Commande : `docker compose down`
- Rôle : arrêter et supprimer le conteneur et le réseau.
- Observation : le conteneur et le réseau ont été supprimés ; aucun fichier ni aucune image n'a été supprimé.

- Répertoire : `/home/alex/cp8/awesome-compose/apache-php`
- Commande : `docker compose ps`
- Rôle : vérifier l'arrêt.
- Observation : aucun conteneur n'est affiché.

- Répertoire : `/home/alex`
- Commande : `curl -i --max-time 3 http://localhost`
- Rôle : constater que l'application ne répond plus après l'arrêt.
- Observation : `curl` a échoué avec le code de sortie 7 : `Failed to connect to localhost port 80`.

- Répertoire : `/home/alex/cp8/awesome-compose/apache-php`
- Commande : `docker compose up -d`
- Rôle : relancer l'application.
- Observation : le réseau et le conteneur ont été recréés.

- Répertoire : `/home/alex`
- Commande : `curl -i --retry 5 --retry-connrefused --retry-delay 1 http://localhost`
- Rôle : vérifier la réponse après le délai de démarrage.
- Observation : `HTTP/1.1 200 OK`, corps `<h1>Hello World!</h1>`, code de sortie 0.

## Explication de `80:80`

Dans `compose.yaml`, `80:80` publie le port 80 de l'hôte sur le port 80 du conteneur. Sur l'hôte, l'adresse `http://localhost` utilise le port situé à gauche des deux nombres. Dans le conteneur, Apache écoute sur le port situé à droite.

## Incidents

- Incident : `curl` avait d'abord renvoyé le code de sortie 52 juste après le redémarrage, avec `Empty reply from server`.
- Diagnostic : Apache n'était pas encore prêt alors que le conteneur venait de démarrer.
- Correction : une seconde vérification après quelques secondes a obtenu `HTTP/1.1 200 OK`.

- Incident : lors du rejeu autonome, le premier `curl` a été envoyé trop tôt et a renvoyé le code de sortie 52.
- Diagnostic : `docker compose up -d` ne garantit pas que Apache a terminé son initialisation.
- Correction : la procédure doit attendre explicitement quelques secondes avant la vérification après un nouveau démarrage.

- Incident : l'accès direct à Docker sans nouvelle session pouvait produire `permission denied` sur `/var/run/docker.sock`.
- Diagnostic : le shell courant ne reflétait pas immédiatement l'appartenance au groupe `docker`.
- Correction : les opérations Docker ont été exécutées dans une session avec le groupe `docker`; sur une nouvelle session Linux normale, `docker compose` doit également devenir accessible sans `sudo`.

## Lot 2

Date: 28/12/2026
État de départ: R-DEP contient README.md, journal.md et procedure-demarrage.md; l’arbre Git était propre; aucun conteneur du parcours n’était en cours d’exécution.

## Lot 2

Date : 28/12/2026

### Étapes 1-2 – état de départ et témoin R-PHP

- Répertoire : `~/cp8/cp8-deploiement`
- Commande : `mkdir incidents schemas; ls; git status`
- Rôle : créer les dossiers livrables et vérifier l’état du dépôt.
- Observation : les dossiers `incidents/` et `schemas/` ont été créés. L’arbre Git était propre.

- Répertoire : `~/cp8/awesome-compose/apache-php`
- Commandes : `docker compose up -d`, `curl -i http://localhost`, `docker ps`
- Rôle : démarrer R-PHP comme témoin occupant le port 80.
- Observation : juste après `up -d`, une première vérification a pu recevoir `Empty reply from server` pendant l’initialisation; après quelques secondes, `curl -i` a obtenu `HTTP/1.1 200 OK` avec `<h1>Hello World!</h1>`. `docker ps` montre le conteneur `apache-php-web-1`, avec `0.0.0.0:80->80/tcp`.

### Étape 3 – lancement de R-WP, premier incident

- Répertoire : `~/cp8/awesome-compose/wordpress-mysql`
- Commandes : `cat compose.yaml`, `grep -n "80:80" compose.yaml`, `docker compose up -d`
- Rôle : lire la configuration puis provoquer volontairement le conflit de port.
- Observation : `compose.yaml` déclare `db` avec `mariadb:11.8`, un volume nommé `db_data`, et `wordpress` avec `ports: 80:80`. Les deux conteneurs ont été créés, mais WordPress n'a pas démarré.
- Ligne exacte d'erreur : `Bind for 0.0.0.0:80 failed: port is already allocated`
- Code de sortie : `docker compose up -d` a échoué avec un code différent de 0.

### Étape 4 – diagnostic du conflit de port

- Répertoire : `~/cp8/awesome-compose/wordpress-mysql`
- Commandes : `docker compose ps`, `docker ps -a`, `docker compose logs --tail 20`, `ss -ltnp`, `curl -i http://localhost`, `echo $?`
- Réponse à la première erreur : elle intervient à la publication du port lors de la création/démarrage réseau du conteneur WordPress, pas au téléchargement des images ni à l'exécution PHP.
- États réels : `wordpress-mysql-db-1` est `Created` et `wordpress-mysql-wordpress-1` est `Created`; aucun des deux n'est `Up`. R-PHP reste `Up`.
- Port 80 : `apache-php-web-1` publie `0.0.0.0:80->80/tcp` dans `docker ps`; cette ligne prouve son occupation.
- Réponse curl : elle vient de R-PHP Apache/PHP, qui affiche encore `<h1>Hello World!</h1>`. Cette page ne prouve pas que R-WP fonctionne.
- Journaux db : aucun message d'erreur ou d'avertissement exploitable n'a été écrit avant l'échec de publication; les conteneurs créés n'ont pas démarré.
- Hypothèse : R-WP ne peut pas publier son port 80 parce que R-PHP publie déjà ce même port; l'indice est l'erreur `port is already allocated` avec la présence de R-PHP sur `0.0.0.0:80`.

### Étape 5 – correction minimale du conflit de port

- Répertoire : `~/cp8/awesome-compose/apache-php`
- Commande : `docker compose down`
- Rôle : libérer le port 80 occupé par R-PHP uniquement.
- Observation : R-PHP et son réseau ont été supprimés; aucun volume n'a été supprimé.

- Répertoire : `~/cp8/awesome-compose/wordpress-mysql`
- Commandes : `docker compose up -d`, `docker compose ps`, `docker ps`, `curl -i http://localhost`
- Rôle : relancer R-WP après la libération du port.
- Observation : `db` et `wordpress` sont tous deux `Up`. `curl -i` retourne `HTTP/1.1 302 Found`, avec `Location: http://localhost/wp-admin/install.php` et l'en-tête `X-Redirect-By: WordPress`, donc la réponse vient de WordPress et non de R-PHP.
- Vérification MariaDB : `docker compose logs --tail 20 db` indique que MariaDB 11.8.10 est prête sur le port 3306. Elle contient l'avertissement `default-authentication-plugin is MySQL 5.6 / 5.7 compatible option. To be implemented in later versions.` Ceci est un avertissement de compatibilité dans cet exemple, pas une preuve que WordPress est installé.

### Étape 6 – résolution du nom db

- Répertoire : `~/cp8/awesome-compose/wordpress-mysql`
- Commandes : `docker compose exec wordpress getent hosts db`, `getent hosts inexistant`, `getent hosts localhost`, `docker network ls`, `docker network inspect wordpress-mysql_default`, `ss -ltnp`, `grep -n "DB_HOST" compose.yaml`
- Observation : dans WordPress, `getent hosts db` retourne `172.19.0.3 db` et le code 0. `inexistant` ne retourne rien et son code est 2.
- Réseau : `docker network inspect` confirme le réseau `wordpress-mysql_default` et les adresses `172.19.0.2` pour WordPress et `172.19.0.3` pour db.
- Localhost : dans le conteneur, `getent hosts localhost` retourne l'adresse IPv6 `::1`; sur le poste hôte, `getent hosts localhost` retourne également `::1 localhost.localdomain` dans cette observation. WordPress qui utiliserait `localhost` comme base tenterait donc son propre conteneur, pas le conteneur db.
- Configuration : `compose.yaml` utilise `WORDPRESS_DB_HOST=db`.
- Adresses dynamiques : la réponse ne doit pas figer `172.19.0.3`, car l'adresse est attribuée dynamiquement; le nom stable `db` doit être utilisé.

### Étape 7 – faute volontaire de chemin de montage

- Répertoire : `~/cp8/awesome-compose/apache-php`
- Commandes : `cp compose.yaml ~/cp8/compose-r-php.sauvegarde.yaml`, `git diff`, `docker compose up -d`, `docker compose ps`, `curl -i http://localhost`
- Modification : une seule ligne a été remplacée; `./app` est devenu `./app-faute`, toujours monté sur `/var/www/html/`.
- Observation : `git diff` montre une suppression et une insertion de cette ligne uniquement. Le conteneur démarre (`Up`) mais `curl -i` retourne `HTTP/1.1 403 Forbidden`.
- Effet Docker : Docker a créé `app-faute/` comme dossier vide sur l'hôte. Ce dossier appartient à `root:root` dans cette observation.
- Hypothèse : le contenu `index.php` n'est plus exposé sous `/var/www/html` parce que la source du montage désigne un autre dossier vide.

### Étape 8 – diagnostic et correction du montage

- Répertoire : `~/cp8/awesome-compose/apache-php`
- Commandes : `docker compose exec web ls -l /var/www/html`, `ls -l`, `cat compose.yaml`, `git restore compose.yaml`, `git diff`, `docker compose up -d`, `docker compose exec web ls -l /var/www/html`, `curl -i http://localhost`
- Comparaison : `/var/www/html` dans le conteneur ne contenait que deux entrées `.` et `..`; `app/` sur l'hôte contient `Dockerfile` et `index.php`.
- Cause retenue : le montage `./app-faute:/var/www/html/` a masqué le contenu normal avec un dossier vide. Ce n'était pas un problème de droits sur `index.php`; Apache ne trouvait pas de fichier dans le dossier servi.
- Correction : restauration uniquement de `compose.yaml` avec `git restore`; recréation du conteneur nécessaire parce que sa configuration Compose avait changé.
- Vérification : `/var/www/html` contient `Dockerfile` et `index.php`; `curl -i` retourne `HTTP/1.1 200 OK` avec `<h1>Hello World!</h1>`.
- Éléments laissés : `~/cp8/compose-r-php.sauvegarde.yaml` reste disponible comme sauvegarde, et le dossier vide `app-faute/` reste sur le système jusqu'au nettoyage prévu ultérieurement. Git ne suivait pas le dossier vide, mais il n'a pas été supprimé automatiquement.

### Étapes 9-12 – marge, rédaction et schéma

- Répertoire : `~/cp8/cp8-deploiement`
- Fichiers créés : `incidents/incident-01-port.md`, `incidents/incident-02-montage.md`, `schemas/trajet-requete-r-wp.md`.
- Observation : les fiches séparent symptôme, hypothèse, cause, diagnostic, correction et vérification. Le schéma est suivi d'un équivalent textuel et d'un tableau visuel.
- Vérification finale : aucun volume n'a été supprimé; les données R-WP restent dans `db_data` si elles avaient été créées.

## Lot 3 — séparer les environnements R-WP

Date : 28/12/2026

### Étape 1 — état initial

- Répertoire : `~/cp8/cp8-deploiement`
- Contrôles : `ls`, `git status`, `docker ps`, `docker compose ls`.
- Résultat : R-DEP était propre au début du lot ; `docker ps` et `docker compose ls` n'affichaient aucun projet actif. Le dépôt `awesome-compose` était toujours à la révision `2fee7d3e736cd8a6576bdbc8ac8b85508b5f5959`.
- Accès Docker : le processus courant n'avait pas le groupe `docker` actif bien que l'utilisateur en soit membre. Les commandes ont fonctionné avec `sg docker -c ...`; le socket est `root:docker` et aucun changement de permission n'a été nécessaire.
- Ressources : le poste disposait d'environ 1,3 Gio de mémoire disponible au contrôle initial. L'instance SIT facultative ne sera démarrée que si les deux instances obligatoires ne mettent pas le poste en difficulté.

### Étapes 2 à 4 — configurations isolées et sans secret

- Lecture de `wordpress-mysql/compose.yaml` : le Compose amont utilise `wordpress:latest`, `mariadb:11.8`, publie `80:80` en dur et définit des identifiants d'exemple en clair. Son fichier n'a pas été modifié.
- Création de `r-wp/.env.sit`, `.env.uat` et `.env.prod` avec les ports 8081, 8082 et 8083, les noms d'environnement respectifs et le débogage activé seulement en SIT.
- Création de `r-wp/compose.override.yaml` : remplacement complet des ports par `!override`, variable `WORDPRESS_DEBUG` et étiquettes `cp8.environnement`; les variables de port et d'environnement sont obligatoires.
- Contrôle `grep -i pass` des fichiers `.env.*` : à relever après exécution.
- Contrôle de la configuration fusionnée avec `docker compose config` : à relever après exécution.

### Étapes 5 à 9 — démarrage, séparation et persistance

- Le contrôle `grep -in pass .env.sit .env.uat .env.prod` n'a affiché aucune ligne et a renvoyé le code 1 attendu.
- `docker compose config` pour UAT a affiché uniquement le port publié `8082` vers le port conteneur `80`, le label `cp8.environnement=uat` et une valeur de débogage vide. SIT a affiché `8081`, `sit` et `1`; la production simulée a affiché `8083`, `prod` et une valeur vide.
- Sans `--env-file`, `docker compose config` a échoué (code 1) en nommant les variables obligatoires `APP_ENV` et `HTTP_PORT`. Compose a aussi signalé que `WP_DEBUG` était vide ; cette variable n'est pas obligatoire.
- UAT (`wp-uat`) et production simulée (`wp-prod`) ont démarré simultanément, puis l'intégration SIT (`wp-sit`) a également démarré sans ralentissement bloquant. `docker ps` a montré six conteneurs actifs, et `docker compose ls` trois projets.
- Publications observées : `8081:80`, `8082:80` et `8083:80`. Les bases utilisaient respectivement `wp-sit_db_data`, `wp-uat_db_data` et `wp-prod_db_data`; les réseaux étaient `wp-sit_default`, `wp-uat_default` et `wp-prod_default`. Les labels étaient `sit`, `uat` et `prod`.
- Réponses HTTP : pendant l'installation, les trois sites ont redirigé vers l'assistant WordPress (`302`). Après installation de UAT et de la production simulée, les pages d'accueil ont répondu `200`.
- WordPress a été installé en français sur UAT (« Site de recette ») et sur la production simulée (« Site production simulée »). Les mots de passe générés automatiquement n'ont pas été copiés dans le journal ou dans le dépôt.
- L'article « Article de recette 01 » a été créé dans la base UAT avec l'API `wp_insert_post` de WordPress, sans enregistrer ni réutiliser de mot de passe d'administration. La page UAT contenait l'article ; la page de production simulée ne le contenait pas.
- Après `docker compose ... down` de UAT, `docker volume inspect wp-uat_db_data` a confirmé que son volume persistait. Après `up -d`, l'article était toujours visible sur UAT et toujours absent de la production simulée.
- L'instance SIT facultative a été démarrée. Le conteneur recevait `WORDPRESS_DEBUG=1`, tandis que UAT recevait une valeur vide. La capacité mémoire disponible était d'environ 1,5 Gio après le démarrage des trois environnements.

### Étapes 10 à 13 — matrice, vérification et arrêt

La matrice des paramètres, commandes, preuves et limites est dans `matrice-environnements.md`. Les trois projets ont été arrêtés avec leur nom et leur fichier d'environnement exacts, sans option `-v`. Après arrêt, `docker compose ls` et `docker ps` n'ont affiché aucun projet/conteneur actif ; `docker volume ls` a toujours listé les trois volumes. Aucun mot de passe d'administration ou mot de passe de base n'a été ajouté à R-DEP.

## Lot 4 — versions, dépendances et manifeste

Date : 28/12/2026

### Étapes 1 et 2 — état initial, origine et copie de R-FIL

- Répertoire : `~/cp8/cp8-deploiement`
- État initial : arbre Git propre après le commit du support 03 ; `docker ps` vide. Les chemins `~/cp8/cp8-r-fil/` et `r-fil/` n'existaient pas. Les volumes des supports précédents ont été conservés.
- Clone source : `git clone https://github.com/MSF-Alexis/cp8-r-fil.git`; `git log -1` a relevé le commit `012f9636c63ca283e87ad1a05de43a89c00ab676`.
- Origine Docker : `awesome-compose` était au commit `2fee7d3e736cd8a6576bdbc8ac8b85508b5f5959`.
- Copie dans `r-fil/` : `compose.yaml`, `README.md`, `.env.example`, `.gitignore`, `app/` et `db/`. `r-fil/.git` n'existe pas.

### Étape 3 — configuration locale

- `cp .env.example .env` a créé `r-fil/.env`, puis deux mots de passe aléatoires propres au laboratoire ont été écrits localement sans être affichés ou consignés.
- Depuis la racine de R-DEP, `git check-ignore -v r-fil/.env` a affiché `r-fil/.gitignore:2:.env`.
- Depuis `r-fil/`, `docker compose config --quiet` a réussi avec le code 0 et sans imprimer la configuration résolue.

### Étapes 4 à 6 — démarrage, disponibilité et première mesure

- Port 8080 : aucun écouteur observé avant le démarrage.
- `docker compose up -d --build` a construit `r-fil-web:dev` depuis `php:8.5-apache`, puis démarré `web` et `db`.
- Les premières requêtes `/` et `/sante.php` ont répondu `503`; le journal PHP indiquait `SQLSTATE[HY000] [2002] Connection refused` pendant l'initialisation de MariaDB. Le journal DB a ensuite indiqué `ready for connections`; le service n'a pas été réinitialisé.
- Les requêtes suivantes ont répondu `200`. La page listait dix contacts fictifs et `/sante.php` renvoyait `OK contacts=10`.
- `docker compose ps`, `docker compose logs --tail 30` et `docker compose config --quiet` ont été utilisés pour vérifier l'état et séparer le démarrage du test HTTP.

### Étape 5 — runtime, extensions et images R-FIL

- `docker compose exec web php -v` : PHP `8.5.14` CLI ; la réponse HTTP indiquait Apache `2.4.72` et PHP `8.5.14`.
- `docker compose exec web php -m` : `pdo_mysql` présent. Aucun numéro de version autonome du module n'est établi.
- `docker compose exec db mariadb --version` : client MariaDB `15.2`. Le journal du serveur identifiait MariaDB `11.8.10-MariaDB-ubu2404`, prête sur le port 3306.
- `docker compose images` et `docker image inspect` : image `r-fil-web:dev`, ID local `sha256:22b8f79458d8432406a3f31c5f21570c68af4beeb01ea8d17cccd1e7cf497984`, plateforme `amd64`; image `mariadb:11.8`, ID local `sha256:2b25eed044d8a905fc485627cd479a424b44561ae5f5a39b63cc3e89edbb20d8`.
- BuildKit a rapporté la résolution de `php:8.5-apache` vers `sha256:482f5e761acf3dae9115046094165205ec33f6492de9d0f1fc714a634f2b2d5e`. Le tag PHP de base n'était pas ensuite inspectable comme image locale. Cette incertitude et la limite du relevé sont décrites dans le manifeste.

### Étape 7 — inventaire de R-WP

- La recette UAT a été démarrée avec ses options du support 03, sans supprimer son volume. La page a répondu `200` et son article de recette était toujours présent.
- `docker compose exec wordpress php -v` : PHP `8.3.38`; `php -m` a relevé `mysqli`, `mysqlnd` et `PDO`, mais pas `pdo_mysql`.
- `grep -n wp_version /var/www/html/wp-includes/version.php` a relevé WordPress `7.2`.
- Le client MariaDB affichait `15.2`; les journaux du serveur indiquaient `11.8.10-MariaDB-ubu2404`, `ready for connections`, et un avertissement sur `default-authentication-plugin`. Le serveur a fonctionné sans modification du Compose.
- `docker compose images` / `docker image inspect` : `wordpress:latest` ID local `sha256:02ef7e6591ddaf2d34d17412c4b2119a49097a125739e59ff4cac4c7866e47e8`; `mariadb:11.8` est la même image locale que celle de R-FIL.
- Volume observé : `wp-uat_db_data`, conservé.

### Étape 8 — déclarations et verrou de R-NODE

- Le clone awesome-compose était toujours à `2fee7d3e736cd8a6576bdbc8ac8b85508b5f5959`.
- Dans `nginx-nodejs-redis/web/package.json`, Express est déclaré `^4.22.3` et le client npm `redis` `3.1.2`. Le verrou indique Express `4.22.3` et `redis` `3.1.2`. `compose.yaml` déclare séparément le service serveur `redis:alpine`; `web/Dockerfile` déclare `node:26-alpine`.
- Le projet R-NODE n'a pas été démarré ; aucune installation ni commande d'audit n'a été lancée. L'ancien numéro majeur du client redis est noté comme point de revue, pas comme preuve de vulnérabilité.

### Étapes 9 et 10 — support PHP et manifeste

- Sources consultées le 28/12/2026 : [PHP supported versions](https://www.php.net/supported-versions.php) et [endoflife.date/php](https://endoflife.date/php), page mise à jour le 20/12/2026.
- PHP 8.5 : support actif jusqu'au 31/12/2027 et support de sécurité jusqu'au 31/12/2029. PHP 8.3 : support actif terminé le 31/12/2025, support de sécurité jusqu'au 31/12/2027.
- `manifeste-deploiement.md` sépare les versions déclarées, constatées et verrouillées, donne une commande de preuve et sa limite, et ne contient aucun mot de passe ni sortie complète de configuration.
- Les images n'ont pas été retéléchargées ou reconstruites entre les relevés. Aucune version n'a été mise à jour.

### Étapes 11 et 12 — revue et arrêt

- `r-fil/.env` est resté exclu par `r-fil/.gitignore`. Le commit inclut la copie source autorisée et les livrables documentaires, pas le fichier `.env`.
- R-FIL et UAT ont été arrêtés sans `-v`. `docker ps` et `docker compose ls` étaient vides ; `r-fil_db_data` et `wp-uat_db_data` existaient toujours.
- La relecture formative n'a pas été simulée.

## Lot 5 — procédure et rejeu manuel

Date : 28/12/2026

### Étape 1 — départ

- Le dépôt R-DEP était propre au commit `8b57637` ; les conteneurs du parcours étaient arrêtés.
- `r-fil/` et `manifeste-deploiement.md` étaient présents ; `r-fil/.env` restait ignoré.
- Les chemins `~/cp8/rejeu/`, `~/cp8/r-fil-lot5.env.prive` et `r-fil-rejeu/` étaient absents. `r-fil-rejeu_db_data` n'apparaissait pas dans les volumes.

### Étape 2 — procédure avant rejeu

`procedure-deploiement.md` a été écrite avec les préconditions, les chemins de chaque cible, les validations, la recréation de `.env`, le démarrage, les contrôles métier, l'arrêt et le retour à la référence. Le document indique explicitement que le retour arrière ne restaure pas une base et ne réalise pas de rollback SQL.

### Étapes 3 et 4 — clone temporaire et publication

- Un premier clone jetable a été fait depuis le dépôt local R-DEP ; son SHA `8b5763767c2fd374d31abb7562e90a23c95d1b4a` correspondait au HEAD principal au moment du test. Son arbre était propre et ne contenait pas `r-fil/.env`.
- Avant suppression, `pwd` indiquait `~/cp8/rejeu`, `ls -la cp8-deploiement` montrait le clone attendu et `git status --porcelain` était vide. Seul ce clone a été supprimé avec `rm -rf -- ~/cp8/rejeu/cp8-deploiement`; `rejeu/` est ensuite resté vide.
- Aucun push GitHub n'a été effectué. Le test a donc été fait depuis un clone local du commit existant, pas depuis GitHub. La disponibilité de la procédure sur le dépôt distant n'a pas été vérifiée.

### Étape 5 — oubli de configuration

- La destination `~/cp8/r-fil-lot5.env.prive` était absente et aucune variable `DB_*` n'était exportée.
- `r-fil/.env` a été déplacé temporairement hors du dépôt. `docker compose config --quiet` a échoué avec le code 1 et a nommé `DB_NAME`, `DB_PASSWORD`, `DB_ROOT_PASSWORD` et `DB_USER`.
- Le fichier a été restauré au même emplacement ; la validation silencieuse a ensuite réussi avec le code 0. Le fichier temporaire n'existe plus.

### Étapes 6 à 8 — rejeu depuis une copie propre

- Un nouveau clone local de R-DEP a été créé sous `~/cp8/rejeu/cp8-deploiement`, au commit `8b5763767c2fd374d31abb7562e90a23c95d1b4a`. Les révisions principale et rejeu correspondaient ; `.env` n'avait pas été cloné.
- Dans le clone, `.env` a été recréé à partir de `.env.example` avec des mots de passe propres au laboratoire. `git check-ignore -v` a confirmé l'exclusion et `docker compose -p r-fil-rejeu config --quiet` a réussi avec le code 0.
- Le port 8080 était libre et `r-fil-rejeu_db_data` n'existait pas. Le projet `r-fil-rejeu` a été construit depuis la copie propre, avec un volume distinct `r-fil-rejeu_db_data`.
- Au premier accès, `/`, `/sante.php` et `/recherche.php?q=Mar` ont répondu `503`. Les journaux applicatifs indiquaient `Connection refused` ; MariaDB a ensuite indiqué `ready for connections`.
- Après disponibilité de la base, les trois requêtes ont répondu `200`. `/` affichait dix contacts ; `/sante.php` renvoyait `OK contacts=10`; la recherche `Mar` retournait une ligne : Martin Claire, à Rouen.
- `docker compose stop` a produit deux conteneurs `Exited (0)` ; après `start`, le service est revenu et la santé renvoyait `OK contacts=10`.
- `docker compose down` a supprimé les conteneurs et le réseau du rejeu, sans supprimer `r-fil-rejeu_db_data`.

### Étapes 9 à 13 — retour à la référence et fermeture

- Le dépôt principal a été relancé avec son `.env` existant et son volume `r-fil_db_data`. La page et `/sante.php` ont répondu respectivement `200` et `OK contacts=10`.
- `r-fil_db_data` et `r-fil-rejeu_db_data` étaient présents et distincts. La référence a été arrêtée sans `-v`; aucun conteneur du parcours n'est resté actif.
- La procédure a été complétée avec les résultats mesurés et le tableau distingue désormais les incidents observés des risques anticipés. La correction individuelle par le formateur n'a pas été simulée.
- Le rejeu a validé la procédure depuis un clone local propre, mais pas la publication GitHub ni un clone distant. Cette limite reste à lever si une publication est demandée.

## Lot 6 — automatiser le déploiement par script

Date : 28/12/2026

### État initial et livrables

- Le dépôt était propre au commit `4c67c2d`. Aucun conteneur n'était actif ; les volumes des supports précédents existaient et ont été conservés.
- Les ports 8084, 8085 et 8086 étaient libres. Les projets et fichiers locaux SIT/UAT/production simulée du lot 6 étaient absents.
- Ajout de `scripts/deploy.sh`, `scripts/check.sh`, leur README et des trois modèles `.env.*.example` sans mots de passe. Les fichiers personnels `.env.sit` et `.env.uat` restent ignorés.
- Les scripts distinguent les erreurs d'usage (2), configuration (3), outils/construction (4), disponibilité (5) et répertoire (6). La configuration Compose est contrôlée avant tout `up`; le vérificateur ne démarre ni n'arrête de service.

### Exécutions et vérifications

- `bash -n scripts/deploy.sh scripts/check.sh` a réussi. ShellCheck n'est pas installé ; aucun paquet n'a été ajouté.
- Les modèles `.env.*.example` sont suivis, tandis que `git check-ignore -v` confirme l'exclusion de `.env.sit` et `.env.uat`. Le fichier SIT contient deux secrets locaux générés pour ce test ; aucun secret n'a été affiché ou versionné.
- `./scripts/deploy.sh` sans argument et avec cible inconnue a rendu le code 2. Un lancement depuis `~/cp8` a rendu le code 6. Les codes correspondants de `check.sh` (argument absent 2, mauvais répertoire 6) ont aussi été vérifiés.
- `./scripts/deploy.sh uat` a rendu le code 3 sur les mots de passe vides du modèle local. Après le refus, aucun conteneur ni volume `r-fil-uat` n'existait.
- Le déploiement SIT a rendu le code 0 sur le port 8084. Il a été lancé avec des valeurs héritées volontairement contradictoires (`HTTP_PORT=9999`, `APP_ENV=prod`, `DB_NAME=wrong`, `APP_VERSION=wrong`) ; le contrôle du conteneur a confirmé `APP_ENV=sit`, le port 8084 et le volume `r-fil-sit_db_data`.
- Deux contrôles initiaux ont observé HTTP 503 pendant le démarrage de MariaDB ; le contrôle suivant a réussi dans la limite prévue. `/`, `/sante.php` et la recherche `Mar` ont répondu 200 ; la santé indiquait dix contacts et la recherche contenait Martin Claire.
- Après l'arrêt ciblé de `web`, `check.sh sit` a rendu le code 5 et n'a pas redémarré le conteneur (`web=exited`, `db=running`). `deploy.sh sit` l'a ensuite rétabli et les contrôles ont réussi.
- `docker compose ... down` a arrêté uniquement SIT, sans `-v`. `r-fil-sit_db_data`, `r-fil_db_data`, `r-fil-rejeu_db_data` et `wp-uat_db_data` sont restés présents ; aucun conteneur n'est resté actif. Aucune cible UAT ou production n'a été démarrée.

## Lot 7 — sauvegarder, restaurer et republier WordPress

Date : 28/12/2026

### État initial et adaptations

- Le dépôt était propre au commit `32de2e8`. Il ne contenait pas de `.gitignore` à sa racine ; celui du lot 7 a été créé sans `*.sql`, avec les exclusions `sauvegardes/`, `sauvegardes-wp/`, `*.sql.gz` et `*.tar.gz`. `git check-ignore` a confirmé les archives compressées et laissé les fichiers SQL ordinaires versionnables.
- Les conteneurs WordPress n'existaient pas, bien que `wp-uat_db_data` et `wp-prod_db_data` soient présents. Six volumes anonymes sans étiquette de projet étaient orphelins. Une inspection avec montages en lecture seule a trouvé le cœur WordPress dans chacun et aucun dossier `wp-content/uploads`; aucun volume n'a été supprimé.
- Les ports 8082 et 8083 étaient libres. Les configurations UAT/prod ont réussi avec l'option MariaDB héritée inchangée. Les deux projets ont été relancés depuis leurs volumes DB ; cette différence avec l'état attendu a été consignée.
- Le PDF n'avait pas de fichier incorporé et aucun PNG n'était dans `~/Downloads`. Un visuel géométrique fictif local (`~/cp8/lot7-media.png`, mode 600) a servi de substitut, sans donnée personnelle.

### CLI, article et média UAT

- Ajout temporaire du service `cli` (`wordpress:cli`, profil `outils`, UID 33:33, `HOME=/tmp`, `volumes_from: wordpress`). La surcharge transitoire a été copiée en mode 600 dans `~/cp8/sauvegardes-wp/compose-lot3-avec-cli.yaml` avant sa modification persistante.
- WP-CLI a confirmé l'article UAT `Article de recette 01` (ID 4), alors que PROD ne contenait que `Bonjour tout le monde !`. Les deux bases étaient accessibles en HTTP, leurs URL étant respectivement `http://localhost:8082` et `http://localhost:8083`.
- Création en UAT de `CP8 – Recette lot 7` (ID 6), avec média joint (ID 7) et texte alternatif `Média de démonstration CP8, lot 7`. URL réelles : `http://localhost:8082/?p=6` et `http://localhost:8082/wp-content/uploads/2026/12/lot7-media-source.png`. L'article n'existait pas en PROD avant reprise ; HTTP a confirmé l'article et le fichier PNG.

### Script et sauvegardes

- `bash -n scripts/backup-wp.sh` a réussi. ShellCheck n'est pas installé. Les refus ont été testés : cible inconnue (2), mot de passe absent (3), mauvais répertoire (6), serveur WordPress actif (5) et destination déjà existante (3). Le refus serveur actif n'a créé aucun dossier ; le nouvel essai du jour a rendu le code 3 et la somme SHA-256 du SQL existant n'a pas changé.
- Après `stop wordpress` sur les deux cibles, les bases sont restées démarrées et les sauvegardes ont réussi. Répertoires : `~/cp8/sauvegardes-wp/uat/2026-12-28/` et `~/cp8/sauvegardes-wp/prod/2026-12-28/`.
- Les deux dossiers contiennent `TERMINE`, `database.sql.gz` et `wordpress.tar.gz`. UAT : SQL 23 823 octets, archive fichiers 42 357 278 octets. PROD pré-reprise : SQL 23 120 octets, archive fichiers 42 352 746 octets. Les dossiers sont en mode 700, les archives en mode 600 ; `gzip -t` et `tar -tzf` ont réussi. L'archive UAT contenait le fichier téléversé et `wp-config.php`. Aucun secret n'a été affiché, enregistré dans le journal ou ajouté à Git.

### Volumes fichiers et reprise PROD

- Après les sauvegardes, `r-wp/compose.override.yaml` a ajouté `wordpress_data:/var/www/html`. Les volumes `wp-uat_wordpress_data` et `wp-prod_wordpress_data` sont distincts ; les archives respectives ont été extraites avec UID 0 pendant que les serveurs étaient arrêtés. Les deux sites ont répondu HTTP 200 et l'article/média UAT étaient toujours présents.
- La base PROD a ensuite été remplacée par l'export UAT, et les fichiers UAT extraits dans le volume PROD. Le dry-run d'URL a prévu 7 remplacements : 2 dans `wp_options.option_value`, 4 dans `wp_posts.post_content` et 1 dans `wp_users.user_url`. Après examen, l'application a réussi ; le second dry-run a indiqué 0. `guid` était exclu et n'a pas servi de critère de réussite.
- `wp_options.home` est resté `http://localhost:8082` en UAT et valait `http://localhost:8083` en PROD. Le post et le média ont répondu 200 aux deux URL ; le PNG (1 388 octets, `image/png`) était demandé à l'origine correspondante. La page restaurée s'est affichée dans le navigateur sans retour vers UAT.
- Publication en PROD de `CP8 – Publication après restauration` (ID 9), visible comme visiteur à `http://localhost:8083/?p=9` et absente de UAT. `/wp-admin/` redirigeait vers le formulaire local (302, formulaire 200). Le mot de passe administrateur antérieur n'étant pas consigné, l'authentification graphique n'a pas été testée ; la création a été faite via WP-CLI avec l'administrateur existant (ID 1), sans exposer de secret.

### Fermeture

- UAT et PROD ont été arrêtés avec `down`, sans `-v`. Aucun conteneur ne reste actif. Les volumes DB, les deux volumes nommés WordPress et les huit volumes anonymes sont conservés ; les archives restent hors dépôt. La sauvegarde ne garantit pas à elle seule l'absence d'un autre écrivain et les extractions superposent les fichiers sans purger les fichiers supplémentaires.

## Lot 8 — migration SQL et tâche planifiée R-FIL

Date : 28/12/2026

### État initial et prérequis

- Le support 07 était commité (`a0e4bc8`) et le dépôt propre. Aucun conteneur ne tournait ; `r-fil-sit_db_data` et les volumes WordPress restaient conservés. Les fichiers personnels `.env.sit` sont restés ignorés par Git.
- Le service `cron` était déjà installé, activé et actif. La crontab utilisateur `alex` était absente ; aucune tâche existante n'a donc été remplacée. Le poste est Xubuntu/Linux et non WSL : aucune modification de `wsl.conf`, installation de paquet ou commande `wsl --shutdown` n'a été nécessaire.
- Le shell courant ne disposait pas directement du groupe Docker actif ; les opérations Docker ont été exécutées avec `sg docker`. Cette adaptation a aussi été nécessaire dans la sonde cron.
- `deploy.sh sit` a démarré uniquement `r-fil-sit` sur le port 8084. La première requête de disponibilité a rencontré le démarrage différé de MariaDB (503), puis le contrôle borné a réussi. Avant migration : dix contacts, table `contacts` en InnoDB, aucune colonne `telephone` et aucune table `schema_migrations`.

### Migration et refus de seconde application

- Ajout de `migrations/001_ajout_telephone.sql` : création InnoDB de `schema_migrations`, ajout de `telephone VARCHAR(30) NULL`, puis insertion de la version après l'ALTER. Aucun fichier `r-fil/db/init/` n'a été modifié.
- Ajout de `scripts/migrate.sh apply|backup {sit|uat|prod}`. Il sélectionne le projet et le fichier local, contrôle le registre et le schéma, sauvegarde avant DDL, vérifie gzip et empreinte les colonnes d'origine. `bash -n` a réussi.
- `apply sit` a créé la sauvegarde préalable `~/cp8/sauvegardes-r-fil/sit/2026-12-28_17-26-29/r-fil-sit.sql.gz` (1 238 octets), puis la migration. La colonne observée est `varchar(30):YES`, le registre contient une entrée et les dix contacts sont inchangés (SHA-256 `5c27f31bdd6c90d0ff4603ad5370f62c2cccecfa3718859e8ef9b67e138fd36c`). `check.sh sit` et `/` ont répondu 200.
- La seconde commande `apply sit` a rendu le code 4 avec le message de migration déjà enregistrée ; le nombre de dossiers de sauvegarde n'a pas augmenté. Aucune nouvelle instruction SQL n'a été exécutée.
- Après ajout d'un garde-fou contre les chemins de sauvegarde situés dans le dépôt, SIT a été relancé pour une vérification finale : la seconde application a encore été refusée sans nouveau dump, le mode `backup` a créé `2026-12-28_17-32-11/r-fil-sit.sql.gz` (1 400 octets, mode 600) et HTTP est resté à 200. SIT a été arrêté de nouveau sans supprimer son volume.

### Sauvegarde et cron

- Le premier test manuel de `backup sit` a révélé l'absence d'`umask 077` dans la version initiale du script : deux dumps créés en mode 664 étaient dans des dossiers 700. Le script a été corrigé avec `umask 077` et les deux fichiers existants ont été restreints à 600. Le nouveau test manuel du 17:27:24 a produit un dump gzip de 1 400 octets en mode 600.
- Une sonde temporaire utilisateur, avec `SHELL=/bin/bash`, un `PATH` explicite et un appel `/usr/bin/sg docker`, a été installée sans `sudo`. Le 28/12/2026 à 17:28:02 CET, cron a réellement exécuté `backup sit` et journalisé le nouveau chemin `~/cp8/sauvegardes-r-fil/sit/2026-12-28_17-28-02/r-fil-sit.sql.gz` (1 400 octets). `gzip -t` a réussi ; le dossier est en mode 700, le dump en mode 600 et le journal `~/cp8/cron-r-fil.log` en mode 600.
- La crontab temporaire a été comparée à son fichier d'installation, retirée, puis vérifiée à l'état initial absent. SIT a été arrêté avec `down` sans `-v` ; `r-fil-sit_db_data` existe toujours. Les sauvegardes et le journal restent hors dépôt. Aucun service WordPress n'a été démarré ou modifié.

### Documentation et limites

- Création de `crontab.md` et `faisabilite-08.md`, mise à jour de la procédure, du manifeste, du README, de la documentation des scripts et de la suite pédagogique 07→08.
- Le cron du poste fonctionne uniquement si le moteur Docker est disponible et si le compte a ses droits ; cette machine nécessitait `sg docker`. Une tâche cron ne tourne pas quand l'hôte est arrêté. Les données SQL et le code applicatif sont versionnés séparément ; seuls les schémas SIT ont été migrés.
- ShellCheck n'est pas installé. Les dumps ne sont ni chiffrés ni versionnés ; ils sont réservés à ce laboratoire et ne sont pas des sauvegardes de production.

## Lot 9 — tests logiques et premiers tests d'intégration

Date : 29/12/2026

### Départ et runtime

- Le dépôt était propre au commit `7044835`. SIT était migré avec dix contacts, `ville`, `telephone` et le suivi 001 ; les deux tables `contacts_lot9_secours` et `contacts_lot9_incomplete` étaient absentes. Les conteneurs étaient arrêtés, le cron actif et la crontab utilisateur absente.
- `tests/` et les trois destinations de sauvegarde documentaire hors dépôt n'existaient pas. Les copies préalables de `scripts/check.sh`, `scripts/README.md` et `procedure-deploiement.md` ont été créées et comparées octet par octet avant édition.
- Node était absent de l'hôte malgré le prérequis indiqué dans le support. Après accord de l'utilisateur, installation du paquet Ubuntu `nodejs` 24.19.0 et de ses dépendances ; aucune installation npm n'a été faite. `node:test`, `node:assert/strict`, `fetch` et `AbortSignal.timeout` ont été vérifiés. La branche Node 24 est LTS selon la page officielle consultée.
- `deploy.sh sit` a lancé uniquement `r-fil-sit`. Un HTTP 503 transitoire a précédé la disponibilité de MariaDB ; la boucle bornée a ensuite rendu le code 0.

### Suite HTTP et panne de base

- Création de `tests/r-fil.test.js` en CommonJS, sans `package.json`, dépendance npm ni navigateur. La cible et les modes sont validés ; les requêtes locales suivent des redirections manuellement et ont chacune un signal de 5 secondes.
- Le premier nominal a réussi : trois résultats Node rapportés, trois réussis. Il vérifie HTTP 200, le contact `claire.martin@example.com` et le texte `OK contacts=10`.
- Après `cfil stop db`, `web` est resté actif. Le nominal est devenu rouge (code 1), car `/` et `/sante.php` ont réellement renvoyé 503 au lieu de 200. Le mode `db-down` a reçu les deux 503 et rendu le code 0 (trois résultats rapportés, trois réussis). Aucun refus de connexion n'a été assimilé à une réponse 503.
- Après `cfil start db`, `deploy.sh sit` a attendu la disponibilité ; le même nominal a retrouvé trois réussites sans modification des assertions.

### Panne de schéma et restauration

- Avant le DDL, `migrate.sh backup sit` a créé et vérifié `~/cp8/sauvegardes-r-fil/sit/2026-12-29_09-14-22/r-fil-sit.sql.gz` (1 403 octets, mode 600). Les noms de secours étaient absents.
- `contacts_lot9_secours LIKE contacts` puis `INSERT ... SELECT` ont produit 10 lignes contre 10 ; les 10 lignes jointes par ID correspondaient sur toutes les colonnes avec `<=>`. Seulement après ces contrôles, `ville` a été supprimée de la table active SIT.
- Sous cette panne, `/` a rendu 503 tandis que `/sante.php` a rendu 200 avec `OK contacts=10`. Le nominal a échoué sur la page et a réussi son assertion santé : le point de santé ne lit que le compte, et ne détecte donc pas l'absence de `ville`.
- Le renommage contrôlé a remplacé la table active incomplète par la copie complète. `contacts` compte toujours 10 lignes, `ville` et `telephone` sont présentes et `001_ajout_telephone` est toujours suivi. `contacts_lot9_incomplete` contient les dix lignes incomplètes comme trace ; elle n'a pas été supprimée. Le nominal est revenu à trois réussites.

### Intégration du contrôle et fermeture

- `scripts/check.sh` exige maintenant Node et le fichier de tests lisible ; après les précontrôles HTTP, il impose `R_FIL_MODE=nominal` et n'affiche le succès qu'après le test. `bash -n` et `./scripts/check.sh sit` ont réussi. Avec `R_FIL_MODE=db-down` hérité alors que SIT était sain, le contrôle a tout de même exécuté et réussi le nominal.
- Les valeurs non valides de `R_FIL_ENV` et `R_FIL_MODE` ont chacune rendu un code non nul et un message explicite. Les deux scénarios et la classification des contrôles sont documentés ; le statut de santé n'est pas présenté comme une preuve suffisante.
- Les fichiers de sauvegarde et le dump SQL restent hors dépôt ; aucun secret, sortie brute ou fichier `.env` n'a été publié. Les sauvegardes, le volume SIT et la table d'expérience incomplète sont conservés. Les tâches cron restent retirées.

## Lot 10 — repérer et corriger des vulnérabilités de déploiement

Date : 29/12/2026

### Démonstration R-FIL

- SIT a été redémarré depuis son volume sans `-v`. La recherche normale de `Mar` retournait Claire Martin. Avec une valeur contenant `%` et une syntaxe SQL locale, la requête vulnérable a retourné dix contacts; le test d'injection a échoué sur l'élargissement, avec code 1.
- `r-fil/app/src/recherche.php` utilise maintenant une requête PDO préparée avec un paramètre lié. Le joker LIKE est inclus dans la valeur liée. Après reconstruction et redémarrage, les tests d'injection sont verts et les tests nominaux restent verts.
- Le port R-FIL est limité à `127.0.0.1` dans Compose. `r-fil/.env` est en mode 600. `scripts/migrate.sh` et `scripts/` sont en mode 750 pour retirer l'écriture groupée constatée.

### Externalisation R-WP

- Une copie locale de `r-wp/compose.yaml` a été créée depuis la ressource Compose amont. Le modèle MariaDB local retire l'option `default-authentication-plugin` héritée et conserve `db_data`; les volumes nommés WordPress existants n'ont pas été supprimés.
- `r-wp/.env.secrets` contient les variables obligatoires dans un fichier mode 600, ignoré par Git. Le fichier secret n'est pas reproduit dans la fiche ou le journal.
- UAT et PROD peuvent être configurés avec les deux fichiers env locaux et le fichier privé. UAT a démarré avec les volumes existants, a été arrêté pour sauvegarde, puis redémarré; HTTP 200 a été vérifié sur le port 8082.
- `backup-wp.sh` utilise maintenant `r-wp/compose.yaml`, lit le fichier secret avec Compose et écrit uniquement le chemin de sauvegarde sur sa sortie standard. Une sauvegarde UAT du 29/12/2026 a produit des archives mode 600 sous `~/cp8/sauvegardes-wp/uat/2026-12-29/`; `gzip -t` et `tar -tzf` ont réussi.

### R-NODE et historique

- R-NODE n'a pas été modifié. Redis reste publié sur 6379 dans le Compose amont et `redis` reste fixé à 3.1.2. Cette constatation n'est pas présentée comme une vulnérabilité exploitée.
- npm était absent et a été installé avec l'autorisation de l'utilisateur. `npm audit --package-lock-only` a trouvé zéro vulnérabilité signalée. `npm outdated redis` a réussi. Aucun `npm install` ni `npm audit fix` n'a été exécuté.
- Les recherches Git sur les historiques R-WP ont confirmé l'intérêt d'une révision d'historique coordonnée pour tout secret réel déjà suivi. Aucun secret n'a été affiché ni reproduit.

### Bilan

- R-FIL est corrigé sur l'injection démontrée et son contrôle est intégré à `check.sh`.
- R-WP utilise une configuration privée, mais une vraie valeur déjà publiée reste à révoquer ou renouveler selon la politique du laboratoire.
- Aucun volume, archive ou conteneur de service n'a été supprimé.

Décision de revue CI : tests et revue avant fusion.

## Lot 15 — transfert R-NODE

Date : 29/12/2026

- R-NODE a été copié depuis `docker/awesome-compose` révision `2fee7d3e736cd8a6576bdbc8ac8b85508b5f5959` dans `r-node/app/` sans modification de cette source.
- `npm ci` a ajouté les dépendances depuis `package-lock.json`. `npm audit` a signalé zéro vulnérabilité. `npm outdated` a proposé Express 5.3.0 et redis 6.4.0, sans appliquer de mise à jour.
- Le témoin amont a démarré quatre services, a atteint HTTP 200 sur le port 80 et a augmenté Redis de 1 à 4. Redis répondait `PONG`.
- Après arrêt de Redis, HTTP 502 a été observé et les trois tests R-NODE ont échoué. Web1 et Web2 sont revenus en erreur liée au nom `redis`, puis Redis a été redémarré.
- Après redémarrage de Redis et de Nginx, les trois tests R-NODE sont verts sur vingt requêtes; les deux instances ont répondu.
- `deploy.sh sit` a rendu le code 0 sur 8281, le mauvais usage a rendu 2, une cible inconnue 2 et la production sans image locale 3.
- `r-node-sit` a été arrêté avec `down` sans suppression de ressource. Le support GitHub distant, le clone propre, la PR et le rejeu silencieux restent à réaliser après publication du dépôt.
