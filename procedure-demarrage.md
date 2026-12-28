# Procédure de démarrage de R-PHP

## Objectif et périmètre

Cette procédure démarre localement l'exemple PHP Apache fourni par Docker sur le port 80 de la machine Linux. Elle ne décrit aucune donnée réelle et n'expose aucune application sur Internet.

## Préconditions

- Linux avec Docker Engine, Docker Compose, Git et curl.
- Accès réseau pour télécharger les images lors du premier lancement.
- Port 80 libre sur la machine hôte.
- Une connexion Internet vers GitHub.
- Aucun travail requis sous `/mnt/c`.

## 1. Vérifier les outils

Répertoire de départ : `~`

Commandes :

```bash
pwd
docker compose version
curl --version
git --version
```

Résultat attendu : `pwd` commence par `/home/` et chaque outil affiche sa version.

## 2. Créer le dossier de travail

Répertoire de départ : `~`

Commandes :

```bash
mkdir -p ~/cp8
cd ~/cp8
pwd
```

Résultat attendu : le chemin absolu affiché se termine par `/cp8`.

## 3. Récupérer R-PHP à la révision figée

Répertoire de départ : `~/cp8`

Commandes :

```bash
git clone https://github.com/docker/awesome-compose.git
cd awesome-compose
git checkout 2fee7d3e736cd8a6576bdbc8ac8b85508b5f5959
git status
git log -1 --oneline
```

Résultat attendu : `HEAD` est détachée sur `2fee7d3` et l'arbre de travail est propre. Ne modifiez aucun fichier de ce dépôt.

## 4. Se placer dans le répertoire Compose

Répertoire de départ : `~/cp8/awesome-compose`

Commandes :

```bash
cd apache-php
pwd
ls -l
```

Résultat attendu : le répertoire contient `compose.yaml`, `README.md` et le dossier `app`.

## 5. Lancer l'application

Répertoire de départ : `~/cp8/awesome-compose/apache-php`

Commande :

```bash
docker compose up -d
docker compose ps
docker compose logs
```

Résultat attendu : le premier lancement construit l'image et télécharge les dépendances. `docker compose ps` affiche le service `web` à l'état démarré avec `80:80`.

## 6. Vérifier l'application

Répertoire de départ : n'importe quel répertoire Linux

Commande :

```bash
curl -i http://localhost
echo $?
```

Résultat attendu : la première ligne est `HTTP/1.1 200 OK`, le corps contient `<h1>Hello World!</h1>` et `echo $?` affiche `0`.

Vérification supplémentaire :

```bash
curl -i http://localhost/inexistant.php
echo $?
```

Résultat attendu : `HTTP/1.1 404 Not Found`. Le code de sortie de curl peut être `0`, car un serveur a répondu.

## 7. Arrêter l'application

Répertoire de départ : `~/cp8/awesome-compose/apache-php`

Commandes :

```bash
docker compose down
docker compose ps
curl -i --max-time 3 http://localhost
echo $?
```

Résultat attendu : aucun conteneur n'est affiché, `curl` échoue et `echo $?` affiche une valeur différente de 0. Cette opération ne supprime pas les fichiers ni les images.

## 8. Relancer l'application

Répertoire de départ : `~/cp8/awesome-compose/apache-php`

Commande :

```bash
docker compose up -d
```

Attendez explicitement quelques secondes avant la vérification :

```bash
sleep 3
curl -i http://localhost
echo $?
```

Résultat attendu : `HTTP/1.1 200 OK`, corps `<h1>Hello World!</h1>` et code de sortie `0`.

## 9. Retour à un état propre

Répertoire de départ : `~/cp8/awesome-compose/apache-php`

Commande :

```bash
docker compose down
docker compose ps
cd ~
pwd
```

Résultat attendu : aucun conteneur n'est affiché et le terminal revient dans `/home/alex` ou dans le répertoire personnel de l'utilisateur. Les fichiers du dépôt et les images restent disponibles.

## Signification de `80:80`

Le nombre de gauche, `80`, est le port publié sur la machine hôte. Le nombre de droite, `80`, est le port utilisé par Apache à l'intérieur du conteneur. Le port publié permet à `curl` sur l'hôte d'accéder au service du conteneur.

## Erreurs fréquentes

### Le port 80 est occupé

Diagnostic :

```bash
docker compose ps
docker ps
ss -ltn '( sport = :80 )'
```

Ne pas arrêter un autre service ou conteneur sans accord. Vérifiez d'abord quelle application publie le port.

### Aucun fichier Compose n'est trouvé

Diagnostic :

```bash
pwd
ls -l
```

Revenez dans `~/cp8/awesome-compose/apache-php`, le répertoire contenant `compose.yaml`.

### Permission refusée sur Docker

Diagnostic :

```bash
id
getent group docker
ls -l /var/run/docker.sock
```

Vérifiez que l'utilisateur appartient au groupe `docker` et ouvrez une nouvelle session si le groupe vient d'être ajouté. Ne travaillez pas hors de `/home/` pour ce parcours.

## Limites

- Exemple local de démonstration.
- Aucune donnée réelle.
- Aucun secret à placer dans le dépôt.
- Aucun exposé sur Internet : l'application reste publiée uniquement sur l'hôte Linux utilisé.
