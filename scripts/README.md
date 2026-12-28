# Scripts de déploiement R-FIL

Lancer les commandes depuis la racine de R-DEP (`~/cp8/cp8-deploiement`). Ces scripts Bash réutilisent `r-fil/compose.yaml`, mais choisissent un nom de projet, un port et un fichier local propres à chaque environnement. Sur l'hôte de validation, l'accès au daemon n'était pas actif dans le shell courant ; les essais ont donc utilisé `sg docker -c 'cd ~/cp8/cp8-deploiement && ./scripts/deploy.sh sit'`. Si Docker est directement accessible dans votre session, lancez la commande sans `sg`.

## Préparation

1. Copier le modèle visé (`r-fil/.env.sit.example`, `.env.uat.example` ou `.env.prod.example`) vers `.env.sit`, `.env.uat` ou `.env.prod`.
2. Compléter localement `DB_PASSWORD` et `DB_ROOT_PASSWORD` avec deux valeurs propres au laboratoire. Ne jamais versionner les fichiers `.env.*`.
3. Vérifier l'exclusion par `git check-ignore -v r-fil/.env.sit r-fil/.env.uat r-fil/.env.prod`.
4. Vérifier que les ports sont libres et que l'instance choisie n'est pas déjà utilisée par une autre personne.

Les modèles publics laissent les mots de passe vides volontairement. Le script impose `HTTP_PORT` et `APP_ENV` pour empêcher qu'une modification locale déplace involontairement une cible.

## Cibles et usage

```bash
./scripts/deploy.sh sit
./scripts/check.sh sit
```

| Cible | Projet Compose | Fichier local | Port |
|---|---|---|---:|
| SIT | `r-fil-sit` | `r-fil/.env.sit` | 8084 |
| UAT | `r-fil-uat` | `r-fil/.env.uat` | 8085 |
| Production simulée | `r-fil-prod` | `r-fil/.env.prod` | 8086 |

`deploy.sh` valide l'argument, les outils, l'accès au daemon, le répertoire, le fichier et la configuration avec `docker compose config --quiet` avant `up -d --build`. Après le démarrage, il appelle `check.sh` jusqu'à 20 fois au maximum, avec 3 secondes entre les tentatives infructueuses. `check.sh` ne démarre ni n'arrête aucun service : il vérifie les services Compose `web` et `db`, puis exige HTTP 200 pour `/` et `/sante.php`. Le contrôle ne vérifie pas le contenu métier ; valider manuellement le contact Martin Claire sur SIT.

## Codes de sortie

| Code | Signification |
|---:|---|
| 0 | Déploiement et contrôles confirmés (`deploy.sh`) ou contrôles réussis (`check.sh`) |
| 2 | Nombre d'arguments incorrect ou cible inconnue |
| 3 | Fichier de configuration absent/illisible ou configuration Compose refusée |
| 4 | Outil ou daemon Docker indisponible, checker absent, ou construction/démarrage en échec |
| 5 | Service absent, requête impossible, HTTP différent de 200 ou contrôles épuisés |
| 6 | Script lancé depuis un répertoire autre que la racine R-DEP |

## Limites et diagnostic

- `set -euo pipefail` aide à détecter des erreurs, mais ne rend pas la construction ou le démarrage atomiques. Une panne opérationnelle ne déclenche aucun nettoyage automatique ; inspecter `docker ps -a`, `docker compose logs` et les volumes avant d'agir.
- Un échec de configuration est refusé avant tout `up`. Les détails de `config` sont masqués pour ne pas afficher les valeurs d'environnement ; diagnostiquez le fichier local sans le publier.
- La boucle borne les tentatives et l'attente entre elles ; `curl` applique des délais par requête (connexion 2 s, transfert 5 s), mais les appels Docker et la durée totale ne sont pas globalement chronométrés.
- Les contrôles HTTP et l'état `running` ne remplacent pas un test métier ni une validation de sécurité. `/` peut répondre 200 sans garantir que le bon jeu de données est servi.
- Aucune commande n'efface conteneur, volume ou fichier de configuration. `down` manuel ne supprime pas un volume, sauf option explicite à ne pas ajouter.
