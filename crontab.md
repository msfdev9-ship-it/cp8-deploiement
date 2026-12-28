# Crontab — sauvegarde R-FIL SIT (support 08)

## Portée et préconditions

La sonde ci-dessous exécute `./scripts/migrate.sh backup sit` une fois par minute pour démontrer une vraie échéance. Elle ne lance jamais une migration. Le compte d'exécution est l'utilisateur `alex`; elle vise uniquement le projet Compose `r-fil-sit`, son volume DB `r-fil-sit_db_data` et sa configuration locale ignorée `r-fil/.env.sit`.

Préconditions : service `cron` actif, dépôt disponible sous `$HOME/cp8/cp8-deploiement`, configuration SIT lisible, base démarrée, moteur Docker accessible au compte et chemin de sauvegarde hors dépôt. Le contexte cron n'est pas celui du terminal interactif : la sonde fixe `SHELL` et `PATH`, utilise `$HOME` et un chemin explicite. Sur cette machine, le shell devait activer le groupe Docker avec `sg`; le wrapper est donc dans la ligne. Il ne faut pas ajouter `sudo` au job.

Avant édition, lire `crontab -l` et conserver toutes les lignes existantes. Les variables `SHELL` et `PATH` s'appliquent à toute la crontab : ne les remplacez pas si d'autres tâches en dépendent. Pour la migration, retirez d'abord la sonde afin qu'aucun export ne coïncide avec du DDL.

## Bloc exact installé pour le test

```cron
# DEBUT CP8 LOT 8 : sonde temporaire de sauvegarde
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
* * * * * cd "$HOME/cp8/cp8-deploiement" && /usr/bin/sg docker -c '/bin/bash scripts/migrate.sh backup sit' >> "$HOME/cp8/cron-r-fil.log" 2>&1
# FIN CP8 LOT 8
```

Les cinq champs sont minute, heure, jour du mois, mois et jour de semaine. `* * * * *` déclenche une fois par minute ; une crontab utilisateur n'a pas de colonne de compte. La date complète est calculée dans le script, pas dans la ligne cron : aucun `%` n'y est présent. Le journal n'affiche que le chemin et la taille du dump ou une erreur, jamais le contenu SQL ni un mot de passe.

## Chemins, preuve et retrait

- Dump : `$HOME/cp8/sauvegardes-r-fil/sit/YYYY-MM-DD_HH-MM-SS/r-fil-sit.sql.gz`.
- Journal : `$HOME/cp8/cron-r-fil.log`.
- Dossiers de sauvegarde : mode 700 ; dumps et journal : mode 600. Le dump est vérifié par `gzip -t`.
- Échéance observée le 28/12/2026 à 17:28:02 CET : `2026-12-28_17-28-02/r-fil-sit.sql.gz`, 1 400 octets ; le chemin figure dans le journal et l'archive gzip a passé son contrôle.
- Retrait : dans `crontab -e`, supprimer uniquement le bloc marqué `DEBUT/FIN CP8 LOT 8`, sauvegarder les autres lignes et vérifier avec `crontab -l`. Une crontab absente avant l'essai doit redevenir absente. Ne laissez pas la sonde tourner après l'échéance démontrée.

La sonde a été retirée après l'essai ; la crontab utilisateur est revenue à son état initial absent. Le journal et les sauvegardes restent hors dépôt. Sur un hôte Linux, utilisez `systemctl status cron --no-pager`; ne faites pas de réglages WSL. Dans WSL, systemd et Docker doivent rester actifs pour l'échéance : un hôte ou une distribution arrêtés ne lancent pas le job. Les dumps ne sont pas chiffrés et cette procédure n'offre aucune garantie de sauvegarde de production.
