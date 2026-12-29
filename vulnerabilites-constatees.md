# Vulnérabilités constatées - support 10

## Périmètre

Cette fiche porte sur R-FIL, R-WP et R-NODE. Elle décrit uniquement les défauts observés dans les ressources locales du parcours. Elle ne remplace pas une revue de sécurité complète ni un test externe.

| Constats | OWASP 2025 | Preuve locale | Correction | Limite |
|---|---|---|---|---|
| Injection SQL R-FIL | Injection | Recherche normale avec `Mar`; avec une syntaxe SQL locale, dix contacts sont retournés et le test devient rouge | Requête PDO préparée avec paramètre lié | Prototype local ; pas de test exhaustif des types de données |
| Secrets R-WP suivis ou historiques | Mauvaise configuration | La base locale doit recevoir les mots de passe DB via un fichier privé ignoré | `r-wp/compose.yaml` exige des variables obligatoires; `.env.secrets` mode 600 et ignore | La correction ne révoque pas un secret déjà utilisé ou publié dans l'historique |
| Publication R-FIL | Mauvaise configuration | R-FIL publie initialement toutes les interfaces locales | Publication limitée à `127.0.0.1` | Le contrôle reste local |
| Permissions R-FIL/R-WP | Mauvaise configuration | `.env` de R-FIL en mode 664 au départ | Mode 600 sur les fichiers privés et 750 sur le répertoire des scripts | Ne prouve pas l'absence d'autres fichiers lisibles |
| Redis publié dans R-NODE | Mauvaise configuration | Redis est exposé sur le port hôte 6379 dans le Compose amont | Constaté sans modification ni correction, exposition à vérifier selon le besoin réel | Aucun exploit n'a été lancé |
| Client redis ancien | Chaîne d'approvisionnement logicielle | `redis` est fixé à 3.1.2 dans `package.json` | Observation seule; aucune modification du clone amont | Anciennété à surveiller, pas équivalente à une vulnérabilité inventée |

## R-FIL

La valeur injectée est restée locale. Avant correction, elle élargissait la recherche à dix contacts et faisait échouer le test d'injection. Après le passage à une requête préparée PDO avec joker dans le paramètre lié, la recherche normale est conservée et la valeur syntaxique reste du texte sans élargissement. Les tests nominal et d'injection sont verts.

## R-WP

Une copie locale de la ressource Compose est assainie : les valeurs de mot de passe ne sont plus déclarées dans le YAML. Les variables obligatoires proviennent de `r-wp/.env.secrets`, mode 600 et exclu du suivi. Un fichier secret déjà utilisé doit être conservé pour les volumes initialisés; il ne doit pas être divulgué dans les sorties. La configuration UAT et sa sauvegarde ont été vérifiées sans changement du nom des volumes.

## R-NODE

R-NODE n'a pas été modifié. `redis:3.1.2` reste fixé dans le manifeste. Redis est publié sur 6379 dans le Compose amont, mais l'interface web rejoint Redis par le réseau Compose. L'exposition hôte n'est pas présentée comme une vulnérabilité exploitée. npm a été installé localement avec autorisation; `npm audit --package-lock-only` a trouvé 0 vulnérabilité signalée à cette date. `npm outdated redis` a réussi.

## Historique Git

Un nouveau commit ne retire pas un secret des anciens objets Git. Les anciens commits peuvent donc encore contenir une ancienne valeur. Une vraie rotation doit être coordonnée avec la révocation ou le renouvellement du secret. Une réécriture d'historique et un push nécessiteraient une décision distincte.
