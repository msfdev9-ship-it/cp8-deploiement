# Faisabilité — support 09 : logique et premiers tests

## Verdict

**Le parcours est faisable avec les consignes du support et les prérequis techniques, avec un encadrement nécessaire pour les manipulations DDL destructives.** Les attentes, modes, ports, délais, sauvegardes, contrôles de copie et procédure de renommage sont suffisamment explicites pour produire les séquences vert/rouge/vert sans toucher aux tests ni aux données WordPress.

Sur cet hôte, le prérequis Node annoncé n'était pas satisfait : `node`, `npm` et `nvm` étaient absents. La séance n'a pu continuer qu'après accord de l'utilisateur pour installer Node.js 24.19.0 via Ubuntu. Le support gagnerait à demander explicitement de vérifier `node --version` avant la séance et à prévoir une branche de préparation si Node manque.

## Éléments effectivement démontrés

- Suite Node CommonJS sans paquet npm : statut, contact connu, corps santé, refus des cibles/modes inconnus, redirections manuelles et timeout par requête.
- Base arrêtée : le nominal est rouge sur les deux réponses 503 ; le scénario `db-down` est vert sur ces réponses contrôlées ; le nominal redevient vert après redémarrage.
- Schéma dégradé : dump gzip contrôlé, copie table de 10 lignes et comparaison intégrale, puis suppression de `ville` seulement après validation. `/` renvoie 503 alors que `/sante.php` reste 200 ; après renommage, le nominal revient au vert et la migration 001 reste présente.
- Le contrôle `check.sh` lance la suite après les précontrôles HTTP, impose le mode nominal même si `R_FIL_MODE=db-down` est hérité, et rend un code non nul si un préalable échoue.
- SIT a été arrêté sans suppression de son volume ; `contacts_lot9_incomplete` est conservée conformément au support. Aucun fichier de tests ne modifie Docker ou SQL.

## Précisions pédagogiques recommandées

- Ajouter une préparation Node explicite et une version minimale garantissant `fetch` et `AbortSignal.timeout`. Node 24 LTS a été utilisé ; aucun paquet npm n'était nécessaire.
- Le PDF indique que la version complète de `check.sh` est fournie « dans la correction », mais aucun fichier de correction n'était joint au support fourni. Les comportements attendus restent assez détaillés pour l'implémenter, mais un diff de référence ou une grille de tests rendrait l'exercice plus autonome.
- Le scénario de suppression de colonne est bien encadré, mais comporte plusieurs commandes de copie, de preuve, d'arrêt et de renommage ; conserver l'exigence d'exécuter ces commandes une à une et de vérifier l'état réel avant chaque DDL.
- Rappeler que `check.sh` échoue avant Node si les précontrôles service/HTTP échouent ; dans ce cas le rapport de tests n'est pas exécuté, ce qui n'est pas un résultat vert ou rouge de la suite.

## Limites

Les tests couvrent les contrats décrits sur la cible et les données observées, pas l'ensemble du HTML, l'accessibilité, toutes les lignes, ni la sécurité. Le mode dégradé vert ne valide pas le nominal. La copie `CREATE TABLE LIKE` est une sauvegarde interne adaptée à ce schéma simple, pas une restauration générale ; le dump hors volume reste indispensable. La panne de schéma suppose aucun écrivain concurrent et le recours à un formateur avant l'action destructive.
