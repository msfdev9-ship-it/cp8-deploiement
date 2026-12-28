# Faisabilité du support 03

Date : 28/12/2026

## Étape 1 — état initial

**Statut : faisable.** L'état initial du dépôt, l'absence de projets actifs et la révision figée d'awesome-compose ont été vérifiés. Le socket Docker n'était pas accessible dans le groupe initial du shell ; l'utilisateur appartient toutefois au groupe `docker`, et l'exécution via `sg docker -c` fonctionne sans modifier les droits du socket.

## Étape 2 — lecture du Compose amont

**Statut : faisable.** Le fichier amont a permis d'identifier le port fixe `80:80`, le volume de base `db_data`, les deux services et les identifiants d'exemple en clair. Il n'a pas été modifié.

## Étape 3 — fichiers d'environnement

**Statut : faisable.** Les trois fichiers ont les paramètres requis, et `grep -in pass` n'a retourné aucune correspondance (code 1). Aucun mot de passe ne figure dans R-DEP.

## Étape 4 — surcharge Compose

**Statut : faisable.** `docker compose config` a confirmé que `!override` remplace le port fixe du Compose amont ; chaque environnement obtient son propre port et son label. Sans le fichier d'environnement, Compose a échoué en nommant `APP_ENV` et `HTTP_PORT`.

## Étapes 5 à 7 — démarrage, isolation et marge

**Statut : faisable.** Les instances UAT et production simulée ont démarré simultanément, puis SIT a été ajouté puisque le poste conservait assez de mémoire. Les six conteneurs, ports, volumes, réseaux et labels étaient distincts conformément aux trois noms de projet. Aucun blocage n'a nécessité de remédiation.

## Étapes 8 et 9 — installation WordPress et SIT

**Statut : faisable avec une adaptation.** UAT et la production simulée ont été installées dans le navigateur avec des adresses fictives et des mots de passe générés non consignés. Pour éviter de manipuler ou sauvegarder un mot de passe d'administration, l'article UAT a été publié par `wp_insert_post` dans le conteneur plutôt que depuis l'interface d'administration. Le test répond au critère d'isolation : l'article n'apparaît pas en production simulée.

La troisième instance SIT a démarré. L'environnement du conteneur portait `WORDPRESS_DEBUG=1`, contre une valeur vide pour UAT.

## Étape 10 — matrice

**Statut : faisable.** La matrice présente les rôles, paramètres, commandes, éléments communs, preuves d'isolation et limites de la production simulée.

## Étape 11 — persistance

**Statut : faisable.** Après arrêt de UAT sans `-v`, le volume `wp-uat_db_data` a persisté. Après relance, l'article était toujours visible ; il restait absent de la production simulée.

## Étapes 12 et 13 — revue finale et arrêt

**Statut : faisable.** Les trois projets ont été arrêtés sans supprimer les volumes. `docker compose ls` et `docker ps` étaient vides à la fin ; les volumes SIT, UAT et production simulée restaient présents. La revue du formateur n'est pas simulée.

## Conclusion

**Faisabilité globale : faisable avec le support uniquement, avec une adaptation mineure à l'étape 8.** La seule déviation est l'usage de `wp_insert_post` depuis le conteneur pour publier l'article, afin de ne pas manipuler ni conserver les identifiants d'administration. Les ports, volumes, réseaux, pages HTTP, isolation des données et persistance ont tous été vérifiés.
