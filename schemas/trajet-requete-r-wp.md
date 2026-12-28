# Trajet d'une requête vers R-WP

## Schéma

```text
[Navigateur ou curl]
        |
        | HTTP TCP vers localhost:80
        v
[Port 80 de la machine hôte]
        |
        | Publication 80:80
        v
[Conteneur wordpress-mysql-wordpress-1]
        |  Application Apache/PHP/WordPress
        |  WORDPRESS_DB_HOST=db
        v
[Serveur DNS interne Compose]
        |  Résolution: db -> 172.19.0.3
        v
[Conteneur wordpress-mysql-db-1]
        |
        | MariaDB écoute sur 3306 dans le réseau Compose
        v
[Volume nommé db_data]
```

## Equivalent textuel

Le navigateur ou `curl` envoie une requête HTTP par TCP sur `localhost`, port 80 de la machine hôte. La publication `80:80` du conteneur WordPress redirige cette requête vers le port 80 interne du conteneur Apache/PHP.

WordPress traite la requête et lit `WORDPRESS_DB_HOST=db` dans sa configuration Compose. Le serveur DNS interne du réseau Compose transforme le nom stable `db` en adresse IP dynamique. Dans cette reproduction, `docker compose exec wordpress getent hosts db` a retourné `172.19.0.3 db`.

WordPress joint alors MariaDB sur le réseau Compose. MariaDB écoute sur le port 3306, mais ce port n'est pas publié sur l'hôte: seul le conteneur WordPress publie le port 80. Les données MariaDB sont conservées dans le volume nommé `db_data`.

Le nom `localhost` signifie quelque chose de différent selon celui qui l'utilise. Sur l'hôte, il désigne la machine locale. Dans le conteneur WordPress, `getent hosts localhost` retourne `::1`; WordPress demanderait donc son propre conteneur, pas le conteneur `db`.

## Commandes de preuve

Répertoire : `~/cp8/awesome-compose/wordpress-mysql`

```bash
docker compose exec wordpress getent hosts db
docker compose exec wordpress getent hosts inexistant
docker compose exec wordpress getent hosts localhost
docker network ls
docker network inspect wordpress-mysql_default
grep -n "DB_HOST" compose.yaml
ss -ltnp
```

Dans cette reproduction :

- `db` a été résolu en `172.19.0.3`.
- `inexistant` n'a pas été résolu, avec le code de sortie 2.
- `localhost` a été résolu à `::1` dans le conteneur.
- Le réseau était `wordpress-mysql_default`.
- L'adresse WordPress était `172.19.0.2` et celle de db `172.19.0.3`.
- Le port 80 était publié sur l'hôte; le port 3306 ne l'était pas.

## Tableau

| Élément | Adresse ou port | Qui l'utilise | Preuve |
|---|---|---|---|
| Machine hôte | localhost:80 | Navigateur ou curl | `curl -i http://localhost` |
| Conteneur WordPress | 80 interne, publication 80:80 | Apache/PHP/WordPress | `docker ps` |
| Nom db | résolution interne Compose | WordPress | `docker compose exec wordpress getent hosts db` |
| Conteneur db | 172.19.0.3 dans cette reproduction | MariaDB | `docker network inspect wordpress-mysql_default` |
| MariaDB | 3306 interne, non publié | WordPress | `compose.yaml`, `docker ps`, `ss -ltnp` |

## Glossaire

- **Adresse IP** : numéro identifiant une machine ou un conteneur sur un réseau.
- **Nom de domaine** : nom lisible traduit en adresse IP.
- **Port** : numéro désignant un service précis.
- **HTTP** : protocole de requêtes et réponses entre un client web et un serveur.
- **HTTPS** : HTTP chiffré; il n'a pas été pratiqué dans ce lot.
- **SSH** : protocole d'accès sécurisé à une machine distante; il n'est pas pratiqué dans ce lot et ne sert pas à joindre les conteneurs.
