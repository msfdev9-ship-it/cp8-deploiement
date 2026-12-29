# Suites pédagogiques

Chaque transition indique les acquis nécessaires pour poursuivre et le parcours de remédiation si ces acquis ne sont pas stabilisés.

## Support 02 → support 03 — incidents isolés vers environnements séparés

**Si le support 02 est acquis :** l'apprenant sait relever un conflit de port, remonter d'un symptôme à sa cause, restaurer un fichier suivi sans écraser d'autres changements et vérifier le fonctionnement par HTTP. Il peut maintenant distinguer les rôles SIT, UAT et production simulée, puis isoler plusieurs instances avec leurs propres ports, projets et volumes.

**Si le support 02 n'est pas acquis :** avant de lancer plusieurs instances, refaire le diagnostic du port occupé et du mauvais montage. Vérifier que l'apprenant sait identifier le conteneur responsable, expliquer pourquoi deux publications identiques échouent et confirmer qu'une restauration ciblée ne supprime pas les données. Ne pas poursuivre vers l'isolation multi-environnements tant que ces vérifications ne sont pas comprises.

**Passage au support 04 :** poursuivre lorsque les deux instances UAT et production simulée ont des ports et volumes distincts, que la configuration fusionnée a été contrôlée et qu'aucun secret n'a été ajouté au dépôt. Si ces preuves manquent, reprendre d'abord les commandes `docker compose config`, `docker ps` et `docker volume ls` du support 03.

## Support 03 → support 04 — environnements séparés vers inventaire traçable

**Si le support 03 est acquis :** l'apprenant a distingué ports, projets, réseaux et volumes, validé qu'un contenu UAT ne fuit pas vers la production simulée, et conservé la base après un redémarrage. Il peut maintenant inventorier ce qui tourne dans ces environnements et séparer une version déclarée d'une version mesurée ou verrouillée.

**Si le support 03 n'est pas acquis :** reprendre la fusion Compose, le contrôle des variables obligatoires et les preuves d'isolation avec `docker compose config`, `docker ps` et `docker volume ls`. Ne pas ajouter de nouveau service tant que les noms de projet et les données persistantes ne sont pas distingués.

**Passage au support 05 :** poursuivre lorsque le manifeste associe chaque version à une source et une commande, et expose ses incertitudes sans recopier de secret. Si une déclaration, un verrou npm ou un tag d'image est encore présenté comme une mesure, corriger ces lignes avant d'écrire et rejouer une procédure de déploiement manuel.

## Support 04 → support 05 — manifeste vers procédure rejouable

**Si le support 04 est acquis :** l'apprenant sait retrouver l'origine et la révision du code, distinguer déclaration, mesure, cache et verrou, et expliciter les limites des preuves. Il peut transformer cet inventaire en étapes exécutables par une autre personne, puis tester ces étapes dans un clone distinct.

**Si le support 04 n'est pas acquis :** reprendre le relevé de PHP, des modules, des versions client/serveur et des images avec les commandes adaptées. Ne pas écrire une procédure qui présente un tag comme une mesure ou copie un `.env` personnel ; reprendre le manifeste avant de déployer dans une nouvelle cible.

**Passage au support 06 :** poursuivre lorsque la procédure a été rejouée depuis un clone propre, que les contrôles métier et de santé ont réussi, et que les limites du retour à la référence sont comprises. Si le rejeu exige une étape orale, corriger et vérifier la procédure avant d'automatiser quoi que ce soit.

## Support 05 → support 06 — procédure manuelle vers déploiement contrôlé

**Si le support 05 est acquis :** l'apprenant sait rendre un déploiement rejouable, contrôler ses préconditions et distinguer données persistantes et conteneurs. Il peut traduire chaque étape en script, ajouter une validation préalable et une attente bornée, sans confondre automatisation et atomicité.

**Si le support 05 n'est pas acquis :** refaire le rejeu depuis une copie propre et clarifier le rôle de `.env`, le projet Compose et le volume. Ne pas automatiser une procédure qui dépend d'une étape implicite ou d'une cible ambiguë ; les contrôles avant action doivent être compris avant de les coder.

**Passage au support 07 :** poursuivre si les scripts ont refusé les arguments et la configuration invalides avant tout démarrage, réussi le déploiement nominal, et si le contrôle indépendant a détecté une panne sans redémarrer ni supprimer les ressources. Si l'apprenant assimile encore contrôle de disponibilité et validation métier, reprendre les préconditions et les limites ; le prochain support doit travailler la sauvegarde/restauration, pas masquer cette distinction.

## Support 06 → support 07 — déploiement contrôlé vers reprise de CMS

**Si le support 06 est acquis :** l'apprenant sait cibler un environnement, valider avant action, vérifier une disponibilité de façon bornée et distinguer une panne après démarrage d'un refus préalable. Il peut maintenant protéger les données avant de modifier les montages et séparer l'export SQL des fichiers WordPress.

**Si le support 06 n'est pas acquis :** refaire le test de configuration refusée sans démarrage, puis le contrôle indépendant sur une instance ciblée. Ne pas arrêter ou restaurer plusieurs projets tant que les noms Compose, les ports et les volumes de chaque cible ne sont pas identifiés.

**Passage au support 08 :** poursuivre si les deux sauvegardes sont marquées et vérifiées, la reprise de l'article et du média est visible à l'origine de production simulée, et une nouvelle publication peut être consultée sans apparaître en recette. Si la preuve repose seulement sur `gzip -t` ou un code 0, refaire la vérification applicative ; si le support n'est pas acquis, reprendre la distinction entre SQL, fichiers, URL et volume avant toute migration.

## Support 07 → support 08 — reprise WordPress vers évolution du schéma R-FIL

**Si le support 07 est acquis :** l'apprenant sait distinguer sauvegarde SQL et archive de fichiers, choisir une cible précise, contrôler une reprise et préserver les volumes. Il peut transférer ces réflexes à R-FIL, où l'objectif n'est plus de déplacer un CMS mais de faire évoluer le schéma existant sans perdre les contacts. La sauvegarde précède le DDL ; le registre et la comparaison avant/après établissent des preuves différentes.

**Si le support 07 n'est pas acquis :** reprendre l'identification du projet, des volumes et des archives, ainsi que la validation d'une reprise par le comportement de l'application. Ne pas commencer le lot 8 tant que l'apprenant confond export SQL, fichiers WordPress et données de R-FIL, ou ne sait pas refuser une cible ambiguë. Les tables WordPress ne doivent jamais être touchées pendant cette migration.

**Passage au support 09 :** poursuivre lorsque `001_ajout_telephone` est suivi dans SIT, la colonne est nullable, les dix contacts sont inchangés, une seconde application est refusée, l'application reste disponible et une échéance cron a réellement produit un dump vérifié. Retirer la sonde avant l'arrêt de SIT. Si l'un de ces états n'est pas démontré, diagnostiquer le registre, le schéma ou le contexte cron avant d'ajouter les premiers tests.

## Support 08 → support 09 — évolution de schéma vers preuves de non-régression

**Si le support 08 est acquis :** l'apprenant sait identifier le schéma réellement appliqué, sauvegarder avant DDL, refuser une seconde migration et vérifier une échéance planifiée. Il peut maintenant transformer ces états en contrats HTTP observables et démontrer qu'une application retrouve le nominal après réparation. Le registre de migration ne remplace ni les assertions métier ni le contrôle du comportement dégradé.

**Si le support 08 n'est pas acquis :** vérifier d'abord que SIT est bien la seule cible, que `telephone` et son suivi existent, que les dix lignes sont intactes et que la sonde cron est retirée. Ne lancez pas de panne tant qu'une sauvegarde vérifiée n'est pas disponible ou qu'un état de schéma reste ambigu. Ne réinitialisez ni le volume ni les données pour faire passer les tests.

**Passage au support 10 :** poursuivre lorsque le nominal a été vert, rouge puis vert après arrêt/rétablissement de la base, puis rouge et vert après la panne/réparation de schéma ; `check.sh` impose le nominal et ne valide pas la santé seule. Si la santé reste verte pendant que la page échoue, expliquer précisément cette limite avant d'aborder la recherche et la correction de vulnérabilités.

## Support 09 → support 10 — tests fonctionnels vers sécurité d'exploitation

**Si le support 09 est acquis :** l'apprenant sait rendre un contrat HTTP observable, obtenir un résultat rouge pour une panne réelle, puis revenir au vert après réparation. Il peut maintenant distinguer une injection démontrée localement d'une vulnérabilité supposée, externaliser une configuration confidentielle et préserver les volumes pendant une correction.

**Si le support 09 n'est pas acquis :** reprendre le nominal, le scénario `db-down` et la panne de schéma avant toute modification de recherche. Ne pas classer une simple absence de réponse comme une preuve d'injection ; le test doit démontrer que la valeur est devenue SQL puis vérifier qu'elle reste du texte après correction.

**Passage au support 11 :** poursuivre lorsque la recherche vulnérable a été démontrée en local, la requête PDO est verte, R-WP utilise un fichier privé ignoré et aucune valeur confidentielle n'a été ajoutée au suivi. Si npm échoue ou si les archives WordPress ne sont pas vérifiées, conserver les limites dans la fiche au lieu de présenter un contrôle comme réussi. Les prochains supports ajoutent la CI et ne remplacent pas cette base.

## Support 10 → support 11 — sécurité locale vers intégration continue

**Si le support 10 est acquis :** l'apprenant distingue une faille démontrée, une correction testée et une limite de configuration; il peut maintenant appeler les mêmes contrats dans un job indépendant. Il sait aussi que les secrets doivent rester hors du dépôt et que le résultat CI doit protéger une décision de fusion.

**Si le support 10 n'est pas acquis :** reprendre la preuve rouge→verte de R-FIL et le fichier privé R-WP avant de raisonner sur une CI. Ne pas considérer une étape verte comme une validation des données ou une preuve de sécurité complète.

**Passage au support 12 :** poursuivre lorsque le job porte le nom requis, utilise les tests existants sur une base neuve, échoue réellement sur une régression, devient vert après réparation et impose main. Ici, l'authentification GitHub manque pour publier et observer les exécutions distantes.

## Support 11 → support 12 — intégration continue vers livraison identifiée

**Si le support 11 est acquis :** l'apprenant sait faire diverger une branche, résoudre un conflit réel, lire un contrôle CI et distinguer un échec attendu d'une préparation invalide. Il peut maintenant relier une révision validée à une version, une image et une décision de promotion.

**Si le support 11 n'est pas acquis :** ne poser aucun tag de livraison ni aucune image comme preuve. Reprendre d'abord les branches, la pull request et le workflow; une image construite ne remplace pas une révision validée.

**Passage au support 13 :** poursuivre lorsque 1.0.0 désigne une révision validée, que l'image de recette est identifiée et que la production peut être lancée sans reconstruction. Toute publication de tag ou de release reste en attente du push final.

## Support 12 → support 13 — livraison vers veille opérationnelle

**Si le support 12 est acquis :** l'apprenant distingue une version, un tag, une release et une image, puis refuse une promotion sans preuve CI ou artefact. Il peut maintenant transformer les composants suivis en sources de veille et décisions datées.

**Si le support 12 n'est pas acquis :** ne pas configurer Dependabot comme preuve de mise à jour. Reprendre d'abord la révision du tag, l'identifiant d'image et le résultat CI exact.

**Passage au support 14 :** poursuivre lorsque Dependabot vise les répertoires réels, chaque ligne de veille renvoie au manifeste et une fiche unique explique une décision de report. Les notifications restent limitées aux publications utiles.

## Support 13 → support 14 — veille vers passation documentaire

**Si le support 13 est acquis :** l'apprenant sait dater une source, relier une décision à un composant réel et distinguer une alerte d'une mise à jour. Il peut maintenant transmettre une procédure sans ajouter d'explication orale implicite.

**Si le support 13 n'est pas acquis :** ne pas demander à un formateur de rejouer une procédure fondée sur une veille générique. Reprendre le lien source-manifeste-décision puis ajouter les prérequis vérifiables.

**Passage au support 15 :** poursuivre lorsque le formateur termine un premier rejeu sans aide, que les incompréhensions sont corrigées et qu'un second rejeu réussit sans question orale. Le support suivant transfère cette méthode à R-NODE.

## Support 14 → support 15 — passation R-FIL vers transfert R-NODE

**Si le support 14 est acquis :** l'apprenant peut documenter où agir, quoi vérifier et quand s'arrêter; il peut transférer cette démarche à une pile différente. R-NODE exige aussi de distinguer Nginx, deux applications Express et Redis.

**Si le support 14 n'est pas acquis :** ne pas utiliser R-NODE comme test de documentation. Reprendre le rejet de données anciennes, les prérequis vérifiables et les résultats observables avant de construire une autre pile.

**Fin du parcours 15 :** la séquence est acquise lorsque les scripts démarrent les trois environnements locaux, le test reste rouge pendant une panne Redis et redevient vert après réparation, le manifeste décrit les versions réelles, la procédure est rejouable sans aide et la CI GitHub couvre le retour attendu.
