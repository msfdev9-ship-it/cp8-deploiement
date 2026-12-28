# Faisabilité du support 02

Date du bilan : 28/12/2026

## Étape 1 – Contrôler l’état de départ

**Statut : faisable avec le support uniquement.**

Les commandes sont indiquées, leurs résultats sont décrits, et les dossiers livrables peuvent être créés. Le support ne précise pas explicitement que `docker ps` peut retourner une erreur de permission pour le groupe Docker, mais ce cas peut être traité hors support par l’environnement Linux.

## Étape 2 – Démarrer R-PHP comme témoin

**Statut : faisable avec le support uniquement.**

Le lancement, la vérification HTTP et la lecture de `docker ps` sont explicitement décrits. Le support mentionne que la première attente peut être nécessaire seulement indirectement pour R-WP; sur cette machine, R-PHP a aussi nécessité quelques secondes avant la réponse HTTP.

## Étape 3 – lancer R-WP, premier incident

**Statut : faisable avec le support uniquement.**

Le support demande explicitement de lire Compose, lancer R-WP et conserver l'erreur sans correction. Le téléchargement initial peut prendre plus ou moins de temps selon le réseau et le cache Docker, mais cette variation n'empêche pas l'exercice.

## Étape 4 – diagnostiquer le conflit de port

**Statut : faisable avec le support uniquement.**

Toutes les commandes de diagnostic, leur objectif et les critères d'observation sont indiqués. Sur cette machine, `docker compose logs --tail 20` ne contenait aucun message d'erreur de MariaDB avant que le conteneur ne démarre: cela correspond à un blocage antérieur au démarrage applicatif.

## Étape 5 – corriger au plus juste et vérifier R-WP

**Statut : faisable avec le support uniquement.**

La correction consiste à arrêter R-PHP, à relancer R-WP et à vérifier HTTP. Le support avertit clairement de ne pas utiliser `-v` et explique que le volume `db_data` doit être conservé. La réponse réelle peut être `302` vers la page d'installation plutôt qu'un contenu HTML final; le support demande de relever le statut réel.

## Étape 6 – suivre le trajet d'une requête et la résolution de db

**Statut : faisable avec le support uniquement.**

Les commandes de résolution, les sorties attendues et les notions de réseau sont décrites. Cette machine a confirmé `172.19.0.3` pour `db`, `::1` pour `localhost` dans le conteneur, le réseau `wordpress-mysql_default`, ainsi que l’absence de publication de `3306` sur l’hôte.

**Point à améliorer dans le support :** préciser que les adresses IP sont dynamiques au démarrage et peuvent être différentes d'un essai à l'autre, comme indiqué dans l'encadré, afin que les apprenants ne recopient pas les valeurs comme constantes.

## Étape 7 – provoquer le mauvais chemin de montage

**Statut : faisable avec le support uniquement.**

Le support décrit précisément la ligne à remplacer, la sauvegarde du fichier et les observations attendues. Sur cette machine, Docker a créé `app-faute/` avec le propriétaire `root:root`, comme annoncé, et Apache a retourné `403 Forbidden`.

## Étape 8 – diagnostiquer, corriger et vérifier le montage

**Statut : faisable avec le support uniquement.**

Les commandes permettent de comparer l'intérieur du conteneur, le dossier hôte et Compose. `git restore compose.yaml` remet uniquement le fichier du clone à son état suivi. Le dossier `app-faute/` reste bien à part du suivi Git.

**Point à améliorer dans le support :** indiquer clairement, avant `cp`, que `~/cp8/compose-r-php.sauvegarde.yaml` devient un fichier externe au dépôt R-DEP et ne doit pas être ajouté par erreur au journal ou aux commits. Sur cette reproduction, il a été correctement conservé hors du dépôt R-DEP.

## Étape 9 – marge pour les erreurs probables

**Statut : faisable avec le support uniquement.**

Le support fournit un tableau d'erreurs et des aides progressives. Aucun problème bloquant supplémentaire n'a été rencontré dans la reproduction après les deux incidents principaux.

## Étape 10 – rédiger incident-01-port.md

**Statut : faisable avec le support uniquement.**

Le livrable attendu décrit clairement la structure, les observations, la cause et la correction. Les sorties réelles ont été disponibles grâce aux commandes indiquées.

## Étape 11 – rédiger incident-02-montage.md

**Statut : faisable avec le support uniquement.**

Le support demande explicitement de préciser les éléments laissés après correction. La sauvegarde hors dépôt et le dossier `app-faute/` ont été retrouvés lors de la reproduction.

## Étape 12 – rédiger le schéma du trajet R-WP

**Statut : faisable avec le support uniquement.**

Le support demande les notions essentielles, les commandes de preuve et un équivalent textuel. La distinction entre le réseau hôte et le réseau Compose a été vérifiée sur cette machine.

# Conclusion globale du support 02

**Faisabilité globale : faisable avec le support uniquement.**

Les exercices peuvent être réalisés en autonomie si l'élève dispose déjà des prérequis décrits (Docker démarré, accès réseau, port 80 libre, utilisateur autorisé à utiliser Docker). Les informations nécessaires aux livrables sont présentes. Les principales variations possibles sont le temps de téléchargement initial et les adresses IP dynamiques attribuées aux conteneurs.

**Informations manquantes ou insuffisantes :**

1. Le support ne prévoit pas de façon explicite le cas où l'utilisateur Linux n'appartient pas encore au groupe `docker`; il renvoie vers le formateur plutôt que d'expliquer l'ajout du groupe.
2. Il ne mentionne pas clairement que `curl` peut être envoyé trop tôt après un démarrage Compose et recevoir une réponse vide; cette attente doit être ajoutée ou expliquée aux apprenants.
3. Il indique que les adresses IP sont dynamiques, mais ne montre pas un exemple attendu complet du réseau; la reproduction donne `172.19.0.2` pour WordPress et `172.19.0.3` pour db, à titre illustratif uniquement.
4. Le support annonce qu'un dossier vide peut être créé avec un propriétaire différent, mais l'identifiant exact `root:root` dépend de l'environnement Docker.
5. Pour l'étape Vincent-Rebelle, il demande de vérifier la documentation MariaDB, mais aucune installation de navigateur ou ressource locale n'est exigée. Ce point reste faisable avec accès Internet.
