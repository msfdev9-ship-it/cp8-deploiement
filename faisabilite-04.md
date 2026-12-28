# Faisabilité du support 04

Date : 28/12/2026

## Étapes 1 et 2 — état initial et source R-FIL

**Statut : faisable.** Les projets étaient arrêtés, les volumes préexistants conservés et les chemins source/copie absents. Le clone R-FIL a été récupéré au dépôt demandé ; son commit complet a été noté. Les fichiers précis du cours ont été copiés sans `.git`.

## Étape 3 — configuration locale

**Statut : faisable.** Le modèle `.env.example` a été copié vers `.env`; deux mots de passe aléatoires réservés à ce laboratoire ont été créés localement. La règle d'exclusion a été confirmée par `git check-ignore -v`, et `docker compose config --quiet` a réussi sans révéler de valeurs.

## Étapes 4 à 6 — démarrage, disponibilité et mesures

**Statut : faisable avec attente.** Le port 8080 était libre. Le premier accès a répondu `503` parce que MariaDB n'était pas encore prête ; les journaux ont montré `Connection refused`, puis `ready for connections`. Sans correction ni suppression de volume, les requêtes suivantes ont répondu `200` et la santé a confirmé dix contacts.

PHP `8.5.14`, Apache `2.4.72`, la présence de `pdo_mysql` et le client MariaDB `15.2` ont été mesurés dans les conteneurs. Les journaux ont établi la version du serveur MariaDB (`11.8.10-MariaDB-ubu2404`), évitant de confondre client et serveur.

Le tag local `php:8.5-apache` n'était pas inspectable par `docker image inspect` après la construction. La sortie de BuildKit a toutefois donné le digest de résolution ; le manifeste conserve les deux faits et ne présente pas le tag comme une mesure immuable.

## Étape 7 — inventaire R-WP

**Statut : faisable.** UAT a redémarré avec son volume existant et a répondu `200`. Les mesures ont trouvé WordPress `7.2`, PHP `8.3.38`, le client MariaDB `15.2`, et le serveur MariaDB `11.8.10`. `mysqli` et `mysqlnd` étaient présents ; `pdo_mysql` n'était pas listé, ce qui n'empêchait pas cette installation WordPress de fonctionner. Le warning d'authentification du Compose amont a été consigné sans modification.

## Étape 8 — R-NODE

**Statut : faisable en lecture seule.** Le commit amont correspondait à la révision attendue. La déclaration Express `^4.22.3` et la déclaration client redis `3.1.2` correspondaient aux résolutions `4.22.3` et `3.1.2` du verrou. Le serveur `redis:alpine` est distinct du client npm. Aucun conteneur n'a été lancé et aucune installation ou commande d'audit n'a été exécutée.

## Étapes 9 et 10 — support PHP et manifeste

**Statut : faisable.** Les échéances des branches PHP réellement mesurées ont été recoupées sur le site officiel PHP et endoflife.date à la date du relevé. Le manifeste donne les commandes, répertoires et limites des preuves ; il distingue notamment tag, version runtime, image locale, commit de code et verrou npm.

## Étapes 11 et 12 — revue et fermeture

**Statut : faisable.** Le `.env` local est resté ignoré et non préparé au commit. R-FIL et UAT ont été arrêtés sans suppression de volumes. La correction individuelle par un formateur ne peut pas être reproduite ici.

## Conclusion

**Faisabilité globale : faisable avec le support uniquement.** L'aléa prévu du premier `503` s'est produit et s'est résolu avec la disponibilité de MariaDB. La limite principale relevée est que l'image de base PHP construite n'était pas inspectable sous son tag local après le build ; le digest de résolution a été enregistré à partir de BuildKit, sans l'assimiler à un pin du Dockerfile.
