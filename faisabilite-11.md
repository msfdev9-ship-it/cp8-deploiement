# Faisabilité du support 11

## Résultat global

**Partiellement faisable sur cette machine; l'exercice GitHub distant est bloqué par l'authentification HTTPS du dépôt.**

## Réalisé localement

- Atelier de branches `atelier/revue-a` et `atelier/revue-b`.
- Conflit réel sur une ligne du journal, résolu en conservant les deux propositions.
- Workflow `.github/workflows/ci.yml` créé avec job `cp8-rfil-tests`, tests nominaux et d'injection, secrets nommés, permissions limitées et nettoyage du projet éphemère.

## Bloqué à distance

- Publication des commits et des branches sur GitHub.
- Création des secrets Actions.
- Observation des exécutions R1/R2/R3.
- Installation de la règle de protection et démonstration interactive du merge bloqué.

## Ce qui manque

Un jeton GitHub valide configuré pour le remote HTTPS, ou un remote SSH avec clé autorisée. Aucun secret réel n'a été ajouté au dépôt.
