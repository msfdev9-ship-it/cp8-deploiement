# Procédure de promotion R-FIL

## Périmètre

Cette procédure porte sur la promotion locale de R-FIL 1.0.0 depuis UAT vers la production simulée. Elle ne reconstruit pas l'image et ne publie pas vers un serveur externe.

## Décision préalable

1. Lire sur GitHub la CI du commit exact désigné par le tag.
2. Refuser toute révision dont le contrôle est inconnu ou rouge.
3. Vérifier que le tag annoté résout vers le commit validé.

## Construire la recette

Dans `.env.uat`, conserver les paramètres locaux et définir `APP_VERSION=1.0.0`. Déployer normalement avec `./scripts/deploy.sh uat`. Vérifier le pied de page et l'identifiant de `r-fil-web:1.0.0`.

## Promouvoir

Dans `.env.prod`, définir `APP_VERSION=1.0.0`. Exécuter `./scripts/deploy.sh prod --no-build`.

La commande refuse avant toute action si la version est absente ou invalide, ou si l'image locale n'existe pas. Elle ne lit pas GitHub et ne peut pas prouver seule la CI.

## Vérifier

Comparer l'image locale à l'image utilisée par les conteneurs UAT et production simulée. Vérifier `/` et `/sante.php` sur les ports 8085 et 8086.

## Refus d'une candidate

Une pré-version reste refusée par la promotion tant que sa CI échoue. Consigner la révision GitHub rouge, ne pas ajouter de contournement au script et ne pas reconstruire pour masquer le refus.
