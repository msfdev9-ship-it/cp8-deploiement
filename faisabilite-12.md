# Faisabilité du support 12

## Résultat global

**Support localement préparé; la release, le tag publié et la preuve CI distante restent bloqués par l'authentification GitHub.**

## Réalisé

- CHANGELOG et procédure de promotion créés.
- `scripts/deploy.sh` accepte `--no-build` en production, vérifie la version stable et l'image locale avant démarrage.
- Aucun volume ni contenu local n'est supprimé.

## Bloqué à distance

- Fusion des changements par PR sur main protégé.
- Création du tag annoté publié.
- Release GitHub et lecture du contrôle CI exact.

## Limite

Le script ne consulte pas GitHub: la lecture de la CI reste une décision humaine documentée.
