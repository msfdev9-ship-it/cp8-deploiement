# Faisabilité du support 05

Date : 28/12/2026

## Étapes 1 à 3 — état initial et procédure

**Statut : faisable.** Les projets étaient arrêtés, `r-fil/.env` ignoré, et les cibles `rejeu/`, le fichier temporaire privé et le volume du rejeu absents. La procédure couvre les préconditions, commandes, critères de passage, contrôle métier, arrêt et limites du retour à la référence.

La validation silencieuse `docker compose config --quiet` a réussi avec la configuration locale. Le test réel de retrait temporaire du `.env` a échoué proprement avec le code 1 et a nommé les variables DB absentes ; après restauration, la validation a réussi avec le code 0.

## Étapes 4 à 6 — référence et clone jetable

**Statut : faisable avec une adaptation.** Le premier clone a correspondu au commit local `8b5763767c2fd374d31abb7562e90a23c95d1b4a`, a été vérifié propre puis supprimé à son chemin exact. Le dépôt n'a pas été poussé sur GitHub ; le rejeu a donc utilisé un clone local propre. La vérification d'un clone distant reste à faire après publication.

## Étapes 7 et 8 — construction et contrôle métier

**Statut : faisable.** Le clone de rejeu utilisait la même révision que le dépôt principal. Son `.env` a été recréé depuis le modèle, ignoré par Git et validé sans afficher ses valeurs. L'image a été reconstruite avec les couches locales en cache ; les services ont créé un volume de données distinct.

Le premier accès a répondu `503` pendant l'initialisation MariaDB, comme le support l'anticipe. Après le message `ready for connections`, la page a répondu `200` avec dix contacts, le point de santé `200` avec `OK contacts=10`, et la recherche `Mar` `200` avec exactement le contact repère Martin Claire.

## Étape 9 — arrêt, relance et retour arrière

**Statut : faisable.** `stop` puis `start` ont rétabli les conteneurs ; la santé est restée `OK contacts=10`. `down` a supprimé les conteneurs et le réseau sans supprimer `r-fil-rejeu_db_data`. La référence a redémarré avec `r-fil_db_data` intact et a répondu `OK contacts=10`. Les deux volumes étaient distincts.

## Étapes 10 à 13 — correction et fermeture

**Statut : faisable avec limites.** La procédure cite les deux incidents réellement observés (variables DB absentes et disponibilité MariaDB retardée) et sépare les autres erreurs anticipées. Les instances ont été arrêtées sans suppression des bases. La validation par un formateur n'a pas été simulée.

La publication distante et le clonage GitHub n'ont pas été exécutés ; la procédure contient l'URL modèle avec `VOTRE_IDENTIFIANT_GITHUB` et devra être testée sur la référence distante lorsqu'elle aura été publiée.

## Conclusion

**Faisabilité technique : démontrée sur un clone local propre.** Le déploiement, les contrôles, l'arrêt/relance et le retour à la référence ont réussi. **Faisabilité de la publication distante : non vérifiée**, car aucun push n'a été effectué.
