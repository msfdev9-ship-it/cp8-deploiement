# Incident 02 - mauvais chemin de montage dans R-PHP

## Contexte

- Date : 28/12/2026
- Application : R-PHP (`apache-php`)
- État de départ : R-WP avait été arrêté; R-PHP était retrouvé en fonctionnement normal.
- Fichier modifié : `~/cp8/awesome-compose/apache-php/compose.yaml`

## Symptôme

Après le remplacement de :

```yaml
- ./app:/var/www/html/
```

par :

```yaml
- ./app-faute:/var/www/html/
```

le conteneur R-PHP restait démarré, mais la requête retournait :

```text
HTTP/1.1 403 Forbidden
```

Docker avait créé un dossier vide `app-faute/`, propriétaire `root:root`, sur l'hôte.

## Commandes de diagnostic réellement utilisées

Répertoire : `~/cp8/awesome-compose/apache-php`

```bash
git diff
docker compose up -d
docker compose ps
docker compose exec web ls -l /var/www/html
ls -l
cat compose.yaml
curl -i http://localhost
```

## Comparaison constatée

Dans le conteneur, `/var/www/html` ne contenait que `.` et `..`. Sur l'hôte, `app/` contenait `Dockerfile` et `index.php`. Dans Compose, la source du volume avait été remplacée par `./app-faute`.

## Hypothèse

Hypothèse : Apache ne trouvait plus `index.php` parce que `app-faute/` masquait le dossier `app/`.

Indice soutenant l'hypothèse : les listes différaient exactement dans la source du montage. Le dossier hôte correct contenait `index.php`, tandis que le dossier monté dans le conteneur était vide.

Hypothèse alternative écartée : ce n'était pas un problème de permissions sur `index.php`, car le fichier existait dans `app/` et le remplacement du chemin modifiait directement le dossier visible par Apache.

## Cause retenue

Une faute dans le chemin source du bind mount a monté un dossier vide sur `/var/www/html/`. Le montage court-circuite le contenu du conteneur précédemment installé à cet emplacement; il masque donc l'application sans arrêter le conteneur.

## Correction minimale

Répertoire : `~/cp8/awesome-compose/apache-php`

```bash
git restore compose.yaml
git diff
docker compose up -d
```

Seul `compose.yaml` a été restauré. Le conteneur a été recréé avec `docker compose up -d` afin que la nouvelle configuration soit appliquée.

## Vérification

`git diff` ne retournait plus de différence.

La commande suivante, dans le conteneur :

```bash
docker compose exec web ls -l /var/www/html
```

a confirmé la présence de `Dockerfile` et `index.php`.

`curl -i http://localhost` a retourné `HTTP/1.1 200 OK` avec `<h1>Hello World!</h1>`.

## Éléments laissés après la correction

- `~/cp8/compose-r-php.sauvegarde.yaml` contient une copie exacte du Compose avant la faute.
- `app-faute/` reste sur l'hôte comme dossier vide créé par Docker.
- Ces éléments sont hors du dépôt Git d'`awesome-compose`; `git status` reste propre.
- Aucun volume n'a été supprimé.
