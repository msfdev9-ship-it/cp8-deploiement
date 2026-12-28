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
