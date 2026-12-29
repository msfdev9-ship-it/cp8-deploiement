# Procédure R-NODE

## Prérequis

- Docker et Docker Compose disponibles.
- Aucun processus n'écoute sur les ports 8281, 8282 ou 8283.
- Le dépôt contient `r-node/app/` sans modification.

## Déployer SIT

Depuis la racine du dépôt:

```bash
./r-node/scripts/deploy.sh sit
./r-node/scripts/check.sh http://127.0.0.1:8281
BASE_URL=http://127.0.0.1:8281 node --test r-node/tests/r-node.test.js
```

Résultat attendu: quatre services démarrés, Redis healthy, HTTP 200 avec `web1` ou `web2`, compteur augmenté exactement de un, et les deux instances observées sur vingt requêtes.

## Tester une panne Redis

```bash
docker compose -p r-node-sit stop redis
BASE_URL=http://127.0.0.1:8281 node --test r-node/tests/r-node.test.js
```

Le test doit échouer avec HTTP 502 ou absence de réponse. Redémarrer:

```bash
docker compose -p r-node-sit start redis
docker compose -p r-node-sit restart nginx
./r-node/scripts/check.sh http://127.0.0.1:8281
```

## Arrêter

```bash
docker compose -p r-node-sit down
docker ps
docker volume ls
```

`down` conserve les ressources nommées mais ne doit pas être remplacé par une suppression volontaire de données. Redis n'utilise aucun volume dans l'exemple.
