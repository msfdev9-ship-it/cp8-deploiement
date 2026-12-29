# Veille opérationnelle

| Composant | Source officielle | Version suivie | Mode de suivi | Fréquence | Impact | Action |
|---|---|---|---|---|---|---|
| PHP R-FIL | https://www.php.net/supported-versions.php | PHP 8.5.14, mesuré dans R-FIL | Calendrier officiel + Dockerfile | Mensuelle | Correctifs runtime, compatibilité Apache/PDO | Garder 8.5 sous surveillance; requalifier l'image avant mise à jour |
| PHP R-WP | https://www.php.net/supported-versions.php | PHP 8.3.38, mesuré dans WordPress | Calendrier officiel | Mensuelle | Fin du support actif passée, sécurité seule | Reporter toute migration jusqu'à sauvegarde, recette et test WordPress |
| MariaDB R-FIL/R-WP | https://mariadb.com/docs/ | mariadb:11.8, serveur 11.8.10 | Page officielle + tag d'image | Mensuelle | Migration de schéma ou compatibilité DB | Dependabot Docker Compose; sauvegarde avant toute montée |
| WordPress | https://wordpress.org/news/ | latest, sans révision exploitée | Lecture manuelle du tag d'image | Hebdomadaire | Compatibilité et données persistantes | Ne pas suivre une référence flottante comme version stable |
| Actions GitHub CI | https://github.com/actions/checkout/releases et https://github.com/actions/setup-node/releases | Commits épinglés dans ci.yml | Dependabot github-actions | Hebdomadaire | Chaîne d'intégration | Examiner chaque PR et conserver un commit de l'action |
| Express | https://github.com/expressjs/express/releases | 4.22.3 verrouillé | Package lock + Dependabot npm hors périmètre | Mensuelle | API web R-NODE | Lire les notes de version avant migration |
| redis npm | https://github.com/redis/node-redis/releases | 3.1.2 verrouillé | Package lock | Mensuelle | Compatibilité R-NODE/Redis | Surveiller; aucune vulnérabilité inventée |

Dernière lecture réelle: 2026-12-29.
