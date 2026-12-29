# Revue de securite - support 10

Date : 2026-12-29

## Perimetre et methode

Revue en lecture seule des points de deploiement identifies dans R-FIL et les scripts du depot. Les constats 2 a 4 concernent aussi des fichiers introduits avant le support 10. Aucune correction n'a ete appliquee lors de cette revue. Aucune valeur de secret n'est reproduite ici.

| # | Severity | File | Lines | Vulnerability | Confidence |
|---|----------|------|-------|---------------|------------|
| 1 | 🟠 HIGH | `r-fil/app/src/recherche.php` | 19 | Le parametre `q` non authentifie est concatene dans une requete SQL `LIKE`, permettant une injection SQL et l'extraction de donnees. | 10/10 |
| 2 | 🟡 MEDIUM | `r-fil/.env` | 17-18 | Le fichier contenant les identifiants de base de donnees est en mode `664`, ce qui le rend lisible par d'autres utilisateurs locaux. | 9/10 |
| 3 | 🟡 MEDIUM | `scripts/migrate.sh` et `scripts/` | — | Le script de migration et son repertoire sont en mode `775`, permettant a un membre du groupe de remplacer le script execute par un operateur. | 8/10 |
| 4 | 🟡 MEDIUM | `r-fil/compose.yaml` | 10-11 | Le port HTTP est publie sur toutes les interfaces reseau, et pas uniquement sur la boucle locale. | 8/10 |

## Mesures recommandees

1. Remplacer la concatenation SQL par une requete PDO preparee et un parametre lie.
2. Restreindre `r-fil/.env` au proprietaire (mode `600`), confirmer qu'il reste ignore par Git et renouveler les identifiants s'ils ont ete exposes.
3. Retirer l'ecriture au groupe sur `scripts/migrate.sh` et `scripts/`, par exemple avec les modes `750` et `750`, apres verification du proprietaire et du groupe attendus.
4. Pour un usage local, lier le port publie a `127.0.0.1`; conserver une exposition reseau uniquement si elle est requise et controlee.

## Limites

Cette revue constate des risques a partir du code et des permissions observees. Elle ne constitue pas une preuve d'exploitation ni une verification de l'accessibilite depuis un reseau externe. Les constats restent a corriger et a valider.
