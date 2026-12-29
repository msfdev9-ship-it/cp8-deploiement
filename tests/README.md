# Tests d'intégration externes R-FIL — support 09

## Périmètre et prérequis

Ces tests HTTP observent R-FIL déjà démarré ; ils ne lancent ni Docker, ni SQL, ni nettoyage de base. Le fichier CommonJS `r-fil.test.js` ne requiert aucun `package.json`, installation npm ou navigateur. Node.js 24.19.0 a été utilisé sur l'hôte ; la branche 24 est LTS selon la [page officielle des versions Node.js](https://nodejs.org/en/about/previous-releases). Vérifiez `node --version`, `fetch` et `AbortSignal.timeout` avant l'exécution.

Choisir explicitement `R_FIL_ENV=sit|uat|prod`. Ports : SIT 8084, UAT 8085, production simulée 8086. Le mode `R_FIL_MODE` vaut `nominal` par défaut ou `db-down`. Toute autre valeur est une erreur. Les deux scénarios sont séquentiels, ciblent `127.0.0.1`, n'acceptent pas les redirections et donnent un délai de 5 secondes à chaque requête avec un signal neuf.

## Commandes et assertions

Depuis la racine de R-DEP, sur une cible disponible :

```bash
R_FIL_ENV=sit R_FIL_MODE=nominal node --test --test-concurrency=1 tests/r-fil.test.js
```

Le nominal attend HTTP 200 sur `/`, le courriel stable `claire.martin@example.com` dans le HTML et le corps exact `OK contacts=10` sur `/sante.php`.

Après avoir arrêté uniquement la base SIT tout en laissant `web` actif :

```bash
R_FIL_ENV=sit R_FIL_MODE=db-down node --test --test-concurrency=1 tests/r-fil.test.js
```

Le mode dégradé attend HTTP 503 sur `/` et `/sante.php`. Un refus de connexion, une redirection ou un délai dépassé échoue : ce n'est pas un 503 reçu. Ce scénario peut être vert pendant une panne, mais ne valide jamais le nominal et ne doit pas servir de feu vert à une livraison.

Les erreurs `fetch` ne sont pas interceptées ni transformées en succès. Le rapport dépend de la version Node et du nombre de sous-tests ; consignez le résultat observé et le code de sortie, pas un exemple fictif.

## Niveaux et objectifs de test

| Contrôle du parcours | Classification | Ce qu'il établit et sa limite |
|---|---|---|
| Fonction PHP isolée sans HTTP ni vraie base | Test unitaire/composant | Aucun test PHP unitaire n'est ajouté ici. |
| Requêtes Node vers HTTP, PHP et MariaDB assemblés | Test d'intégration | Statut, contact connu et contrat dégradé sur cette cible et ces données ; pas une couverture exhaustive. |
| Article et média WordPress relus après reprise | Contrôle contribuant à la recette/acceptation | Vérification manuelle de critères ; ne prouve pas une acceptation globale. |
| Recherche d'écarts aux propriétés de sécurité | Objectif de sécurité | Prévu au lot 10 ; cette suite n'est pas un test de sécurité. |
| Rejouer le nominal après migration ou réparation | Objectif de non-régression | Transversal aux niveaux, pas une étape supplémentaire après l'acceptation. |

## Pannes contrôlées et remise en état

Avant toute panne, vérifier SIT migré, dix contacts, `telephone` et le suivi `001_ajout_telephone`, absence de tâche cron et absence des tables `contacts_lot9_secours` / `contacts_lot9_incomplete`. Un seul opérateur agit ; les tests n'altèrent pas l'état.

1. Déployer SIT avec `./scripts/deploy.sh sit`, vérifier la disponibilité, puis exécuter le mode nominal : vert.
2. Arrêter seulement la base avec `cfil stop db`. Le nominal doit devenir rouge ; le mode `db-down` doit recevoir deux HTTP 503. Démarrer ensuite la même base, attendre sa disponibilité et rejouer exactement le nominal : vert.
3. Pour la panne de schéma, créer d'abord un dump par `./scripts/migrate.sh backup sit`. Vérifier que les deux tables de secours sont absentes, créer `contacts_lot9_secours LIKE contacts`, copier toutes les lignes et comparer les effectifs et toutes les colonnes avec `<=>`. Ne supprimer `ville` qu'après export valide et égalité complète confirmée.
4. Après `ALTER TABLE contacts DROP COLUMN ville`, la page doit rendre 503 et le mode nominal doit échouer, tandis que `/sante.php` peut rester 200 avec `OK contacts=10` : son `COUNT(*)` ne lit pas `ville`.
5. Rétablir la table complète avec le renommage prévu dans le support, relancer le nominal et vérifier la page. Conserver `contacts_lot9_incomplete` comme trace de l'expérience ; ne supprimer ni le volume ni la colonne de migration `telephone`.

Les commandes SQL doivent utiliser la fonction `sqlsit` fournie dans le PDF, qui reprend les paramètres DB du conteneur sans mot de passe littéral dans les arguments. Ne lancez jamais ces pannes dans le fichier de tests ou sur WordPress. La table copiée est un secours interne et ne remplace pas le dump hors volume ; la restauration est un renommage contrôlé dans ce laboratoire, pas une procédure générale de restauration SQL.

## Résultats observés le 29/12/2026

- Node.js `v24.19.0` (branche LTS), sans installation npm. Le premier nominal a réussi : 3 tests rapportés, 3 réussis.
- Base SIT arrêtée seule : le nominal a rendu le code 1, avec 503 reçu au lieu des deux attentes HTTP 200. Le mode `db-down` a reçu les deux 503 et réussi (3 tests rapportés, 3 réussis). Après redémarrage de la même base et contrôle, le nominal a retrouvé 3 réussites.
- Avant la panne de schéma, le dump contrôlé était `~/cp8/sauvegardes-r-fil/sit/2026-12-29_09-14-22/r-fil-sit.sql.gz` (1 403 octets, mode 600). La copie `contacts_lot9_secours` comptait 10 lignes, comme `contacts`; 10 jointures sur ID correspondaient sur toutes les colonnes avec `<=>`.
- Après suppression de `ville`, `/` a répondu 503 tandis que `/sante.php` répondait 200 avec `OK contacts=10`. Le nominal a échoué sur la page, mais son contrôle de santé est resté vert : le `COUNT(*)` ne lit pas la colonne requise par l'annuaire.
- Le renommage contrôlé a rétabli `contacts` avec dix lignes, `ville`, `telephone` et le suivi 001. Le nominal est repassé à 3 réussites ; `check.sh sit` a réussi. La table incomplète `contacts_lot9_incomplete` (10 lignes) est conservée comme trace.
- `check.sh` a aussi réussi avec `R_FIL_MODE=db-down` hérité du terminal : il a bien imposé le mode nominal. Les valeurs inconnues de `R_FIL_ENV` et `R_FIL_MODE` échouent explicitement. La sonde cron reste retirée.

## Test d'injection — support 10

`tests/injection.test.js` est un test CommonJS sans paquet npm. Il vérifie `Mar` sur la recherche normale et exige qu'une chaîne contenant `%` ou une syntaxe SQL reste une donnée sans élargir les résultats. Sur la version vulnérable, la seconde assertion échoue avec un élargissement à dix contacts. Après correction PDO, les deux sous-tests passent.

```bash
R_FIL_ENV=sit node --test --test-concurrency=1 tests/injection.test.js
```
