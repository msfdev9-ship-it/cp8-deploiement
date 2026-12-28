# Incident 01 - conflit de port 80 entre R-PHP et R-WP

## Contexte

- Date : 28/12/2026
- Applications : R-PHP (`apache-php`) et R-WP (`wordpress-mysql`)
- État de départ : R-PHP occupait déjà le port 80 de l'hôte.
- Fichier concerné : `compose.yaml` de R-WP publie `80:80`.

## Symptôme

`docker compose up -d` lancé depuis `~/cp8/awesome-compose/wordpress-mysql` a échoué avec :

```text
Bind for 0.0.0.0:80 failed: port is already allocated
```

Les conteneurs `wordpress-mysql-db-1` et `wordpress-mysql-wordpress-1` ont été créés mais étaient dans l'état `Created`, pas `Up`.

## Commandes de diagnostic réellement utilisées

Répertoire : `~/cp8/awesome-compose/wordpress-mysql`

```bash
docker compose ps
docker ps -a
docker compose logs --tail 20
ss -ltnp
curl -i http://localhost
echo $?
```

Répertoire : `~/cp8/awesome-compose/apache-php`

```bash
docker ps
docker compose ps
```

`docker ps` a montré que `apache-php-web-1` publiait `0.0.0.0:80->80/tcp`. `curl -i` retournait encore `HTTP/1.1 200 OK` avec `<h1>Hello World!</h1>`.

## Hypothèse

Hypothèse : R-WP ne peut pas publier son port 80 parce que R-PHP publie déjà `0.0.0.0:80`.

Indice soutenant l'hypothèse : l'erreur Docker cite explicitement l'allocation du port 80 et `docker ps` associe ce port au conteneur `apache-php-web-1`.

Hypothèse alternative écartée : une erreur MariaDB ou WordPress n'était pas la première cause, car les conteneurs n'avaient pas démarré et l'échec est arrivé à la programmation de la connectivité réseau du conteneur WordPress.

## Cause retenue

Deux applications Compose tentaient de publier le même port hôte 80. Docker autorise un seul bind externe pour `0.0.0.0:80`.

## Correction minimale

Répertoire : `~/cp8/awesome-compose/apache-php`

```bash
docker compose down
```

Puis, depuis `~/cp8/awesome-compose/wordpress-mysql` :

```bash
docker compose up -d
```

Seul R-PHP a été arrêté. Aucun fichier Compose n'a été modifié et aucune option `-v` n'a été ajoutée.

## Vérification

`docker compose ps` a montré `db` et `wordpress` à l'état `Up`. `docker ps` a montré que R-WP publiait `0.0.0.0:80->80/tcp`. `curl -i http://localhost` a retourné `HTTP/1.1 302 Found` avec `X-Redirect-By: WordPress` et l'emplacement `/wp-admin/install.php`.

Les journaux MariaDB ont affiché que MariaDB 11.8.10 était prête sur le port 3306. Ils ont également contenu l'avertissement :

```text
'default-authentication-plugin' is MySQL 5.6 / 5.7 compatible option. To be implemented in later versions.
```

Cet avertissement concerne une option issue de MySQL 5.6/5.7. L'exemple reste démarrable dans cette reproduction, mais ce diagnostic doit faire l'objet d'une vérification avant toute utilisation proche d'une production.

## Ce qui n'a pas été fait

- Aucun volume n'a été supprimé.
- Aucun `docker compose down -v` n'a été utilisé.
- Aucun fichier de configuration n'a été changé pour régler le conflit de port.

Le volume nommé `db_data` a donc été conservé.
