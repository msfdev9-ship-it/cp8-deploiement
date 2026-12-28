# Matrice des environnements R-WP

## Rôle de chaque environnement

- **SIT (intégration)** : environnement de travail pour vérifier l'assemblage technique et activer le débogage. Le rôle précis d'un environnement SIT dépend des conventions de l'équipe.
- **UAT (recette)** : environnement où les utilisateurs prévus valident les comportements avant une livraison. Le rôle précis d'un environnement UAT dépend des conventions de l'équipe.
- **Production simulée** : copie locale représentant la cible de production pour l'exercice. Le rôle de production réel dépend des conventions de l'équipe ; cette instance n'offre pas les garanties d'une production.

## Paramètres

| Environnement | Projet Compose | Port hôte | Fichier d'environnement | Débogage | Volume de base | Réseau | URL |
|---|---|---:|---|---|---|---|---|
| SIT | `wp-sit` | 8081 | `r-wp/.env.sit` | activé (`1`) | `wp-sit_db_data` | `wp-sit_default` | `http://localhost:8081` |
| UAT | `wp-uat` | 8082 | `r-wp/.env.uat` | désactivé | `wp-uat_db_data` | `wp-uat_default` | `http://localhost:8082` |
| Production simulée | `wp-prod` | 8083 | `r-wp/.env.prod` | désactivé | `wp-prod_db_data` | `wp-prod_default` | `http://localhost:8083` |

Les noms de volumes et réseaux ci-dessus sont ceux attendus avec le nom de projet indiqué. Docker les crée au premier démarrage ; vérifiez leur existence avec `docker volume ls` et `docker network ls`.

## Éléments communs et risques

Les instances réutilisent la même structure de services et les images définies par le Compose amont, notamment `wordpress:latest` et `mariadb:11.8`. Le fichier Compose amont contient aussi des identifiants de base de données d'exemple en clair. Ils ne sont pas recopiés ici : ils sont publics et ne doivent jamais être considérés comme des secrets ou utilisés pour une véritable production. Une image taguée `latest` peut changer entre deux déploiements ; elle ne garantit pas une version reproductible.

## Lancer, vérifier, arrêter par environnement

Depuis `~/cp8/cp8-deploiement/r-wp`, les exemples ci-dessous utilisent le chemin absolu du Compose amont et les options propres à chaque instance.

### SIT

```bash
docker compose -p wp-sit --env-file .env.sit -f ~/cp8/awesome-compose/wordpress-mysql/compose.yaml -f compose.override.yaml up -d
docker compose -p wp-sit --env-file .env.sit -f ~/cp8/awesome-compose/wordpress-mysql/compose.yaml -f compose.override.yaml ps
curl -i http://localhost:8081
docker compose -p wp-sit --env-file .env.sit -f ~/cp8/awesome-compose/wordpress-mysql/compose.yaml -f compose.override.yaml down
```

### UAT

```bash
docker compose -p wp-uat --env-file .env.uat -f ~/cp8/awesome-compose/wordpress-mysql/compose.yaml -f compose.override.yaml up -d
docker compose -p wp-uat --env-file .env.uat -f ~/cp8/awesome-compose/wordpress-mysql/compose.yaml -f compose.override.yaml ps
curl -i http://localhost:8082
docker compose -p wp-uat --env-file .env.uat -f ~/cp8/awesome-compose/wordpress-mysql/compose.yaml -f compose.override.yaml down
```

### Production simulée

```bash
docker compose -p wp-prod --env-file .env.prod -f ~/cp8/awesome-compose/wordpress-mysql/compose.yaml -f compose.override.yaml up -d
docker compose -p wp-prod --env-file .env.prod -f ~/cp8/awesome-compose/wordpress-mysql/compose.yaml -f compose.override.yaml ps
curl -i http://localhost:8083
docker compose -p wp-prod --env-file .env.prod -f ~/cp8/awesome-compose/wordpress-mysql/compose.yaml -f compose.override.yaml down
```

Ne pas ajouter `-v` à `down` : les volumes contiennent les bases de données persistantes.

## Preuves d'isolation

Avant démarrage, contrôler que les ports 8081, 8082 et 8083 sont libres. Après démarrage, `docker ps` doit associer un port distinct à chaque conteneur WordPress, et `docker volume ls` doit afficher un volume de base par projet. Publier un article dans UAT seulement, puis vérifier qu'il n'apparaît pas dans la production simulée ; après arrêt et relance de UAT sans suppression de volume, l'article doit toujours être présent.

Constat de la reproduction : les projets `wp-sit`, `wp-uat` et `wp-prod` ont fonctionné simultanément sur 8081, 8082 et 8083. `docker volume ls` a montré les trois volumes distincts ci-dessus, et les étiquettes Compose ont respectivement indiqué `sit`, `uat` et `prod`. Les trois projets ont ensuite été arrêtés sans supprimer leurs volumes.

WordPress a été installé sur UAT et sur la production simulée. La page d'accueil UAT a affiché « Article de recette 01 » ; la page de production simulée a affiché son propre titre et ne contenait pas cet article. Après `down` puis `up -d` de UAT, l'article était toujours présent.

## Limites

La production reste une simulation locale : même poste, mêmes ressources, aucun serveur distinct, aucun domaine et aucune sauvegarde externe. La séparation des ports, projets et volumes démontre une isolation de configuration et de données pour l'exercice ; elle ne remplace ni les contrôles d'accès ni les garanties d'une infrastructure de production.
