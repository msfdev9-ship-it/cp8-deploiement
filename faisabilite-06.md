# Faisabilité du support 06

Date : 28/12/2026

## Préparation et modèles

**Statut : faisable.** Les ports 8084–8086 étaient libres ; aucun conteneur n'était actif. Les trois modèles d'environnement sont versionnables et la règle `.env.*` les exclut tout en autorisant les fichiers `*.example`. La configuration personnelle reste hors de Git.

## Scripts et refus avant action

**Statut : faisable et vérifié sur SIT.** Le déploiement a réussi avec le code 0 sur le port 8084. Deux 503 temporaires pendant l'initialisation MariaDB ont été absorbés par l'attente bornée, puis `check.sh` a confirmé HTTP 200 sur `/` et `/sante.php`. Les contrôles métier complémentaires ont confirmé dix contacts et Martin Claire dans la recherche.

Les refus ont été mesurés : argument absent et cible inconnue rendent 2 ; lancement depuis un mauvais répertoire rend 6 ; configuration UAT à mots de passe vides rend 3 avant toute action. Aucun conteneur ou volume UAT n'a été créé. Une configuration héritée volontairement contradictoire n'a pas détourné SIT de son port, de son environnement ou de sa base.

Le contrôle indépendant a rendu 5 après l'arrêt ciblé de `web`; il a laissé le conteneur web arrêté et la base en marche, sans redémarrage. Le script de déploiement a ensuite rétabli SIT. ShellCheck n'est pas installé ; `bash -n` a réussi.

SIT a été arrêté avec `down` sans `-v`. Son volume et les volumes préexistants sont conservés ; aucun autre environnement n'a été arrêté. UAT et production simulée n'ont pas été déployées ; seules la configuration invalide UAT et la disponibilité des ports/cibles ont été vérifiées.

## Conclusion

**Faisabilité technique : démontrée pour les critères du lot sur SIT.** Les cas nominal, argument absent et configuration invalide sans action partielle ont été exécutés ; le contrôle en panne et l'arrêt avec conservation des données ont aussi été vérifiés. Le support ne demande pas de prouver une mise en production : UAT et production restent des cibles simulées et ne sont pas démarrées.
