# Faisabilité du support 15

## Résultat global

**Faisable localement avec une limite réseau: les validations GitHub, PR et rejeu distant restent à effectuer après publication.**

## Réalisé

- Copie de R-NODE depuis le dépôt amont local sans modification de `app/`.
- `npm ci` réussi depuis package-lock.
- Surcouche Compose avec Redis sans port hôte, healthcheck et dépendances web1/web2.
- Scripts SIT/UAT/prod avec codes 2/3/4/5 conformes à l'exercice.
- Test vert nominal, rouge avec Redis arrêté et vert après récupération.
- Workflow GitHub Actions R-NODE préparé.

## Résultats observés

- npm audit: zéro vulnérabilité signalée.
- npm outdated: Express 5.3.0 et redis 6.4.0 disponibles; aucune mise à jour automatique.
- Déploiement SIT: code 0 sur le port 8281.
- Panne Redis: HTTP 502 et trois tests rouges.
- Retour: les tests sont verts après démarrage Redis et redémarrage Nginx.

## Limites

Le clone propre, la PR, les contrôles distants et le rejeu silencieux du formateur nécessitent GitHub et une seconde personne. Aucun push n'a été effectué.
