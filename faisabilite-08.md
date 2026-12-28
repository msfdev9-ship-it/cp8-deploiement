# Faisabilité — support 08 : migration SQL et tâche planifiée

## Verdict

**Les exercices sont globalement faisables avec le support et les prérequis annoncés**, à condition de maîtriser les bases Bash/SQL des lots précédents et d'avoir un moteur Docker accessible depuis le compte cron. Le périmètre SIT, l'ordre sauvegarde → DDL → suivi, les contrôles de données, le refus d'une seconde application et la preuve d'une vraie échéance sont explicitement décrits. La migration a été appliquée et vérifiée sans toucher à WordPress.

L'autonomie est moins immédiate pour l'écriture complète de `migrate.sh` : le support décrit précisément le comportement attendu, mais ne fournit ni squelette, ni schéma exact de `schema_migrations`. La durée de 30 minutes peut être courte pour un débutant qui doit composer les contrôles SQL, le flux `mariadb-dump | gzip`, les codes d'erreur et les cas d'état partiel.

## Résultats observés

- Avant action : projet `r-fil-sit`, port 8084, volume conservé, dix contacts, table InnoDB, `telephone` et `schema_migrations` absents.
- La sauvegarde préalable a été contrôlée avant le DDL. La colonne finale est `VARCHAR(30) NULL`, une seule ligne `001_ajout_telephone` est suivie, les dix contacts gardent la même empreinte et l'application répond 200.
- La seconde application a été refusée avec code 4 avant une nouvelle sauvegarde. Le mode manuel `backup sit` a fonctionné sans modifier la base.
- Cron était déjà actif sous Xubuntu/Linux. Une échéance réelle à 17:28:02 a créé et journalisé un dump vérifié ; la sonde a ensuite été retirée et la crontab initialement absente est restée absente.
- Aucun paquet, réglage systemd/WSL, secret, fichier `db/init/` ou table WordPress n'a été modifié. `r-fil-sit_db_data` a été conservé après arrêt.

## Informations utiles à ajouter au support

- Définir la structure attendue de `schema_migrations` (colonnes, clé primaire, moteur) ou indiquer explicitement que ce choix fait partie de l'exercice.
- Donner un squelette minimal de `migrate.sh` ou répartir ses exigences en fonctions ; la liste actuelle est complète mais dense pour une réalisation autonome en 30 minutes.
- Préciser les modes recommandés pour les exports (dossier 700, fichier 600, `umask 077`) ; le support demande de protéger dossiers et flux sans donner les valeurs.
- Ajouter un exemple de diagnostic du droit Docker dans cron. Sur cette machine, l'accès nécessitait `/usr/bin/sg docker`; la ligne de crontab générique ne suffisait pas sans ce contexte.
- La branche WSL/systemd est conditionnelle et bien signalée ; sur Xubuntu, `cron` était installé et actif, donc cette partie ne s'applique pas. Une absence de paquet ou de droits demeure une précondition administrative à faire traiter par le formateur.

## Adaptations et limites

Le support mentionne WSL mais le test a utilisé Linux Xubuntu comme demandé ; `systemctl` a confirmé cron actif et aucun redémarrage global n'a été nécessaire. Un 503 transitoire pendant le démarrage de MariaDB a été résolu par la boucle bornée du script existant, puis les contrôles ont réussi. ShellCheck n'était pas installé ; `bash -n`, les commandes Compose, la migration, les contrôles HTTP, le refus de seconde application et l'échéance cron réelle ont été vérifiés.

Les archives SQL sont des dumps locaux non chiffrés, conservés hors dépôt avec des permissions privées. L'exercice suppose l'absence d'écritures concurrentes pendant le dump/DDL et ne démontre pas une restauration complète ni un retour arrière destructif.
