# Suites pédagogiques

Chaque transition indique les acquis nécessaires pour poursuivre et le parcours de remédiation si ces acquis ne sont pas stabilisés.

## Support 02 → support 03 — incidents isolés vers environnements séparés

**Si le support 02 est acquis :** l'apprenant sait relever un conflit de port, remonter d'un symptôme à sa cause, restaurer un fichier suivi sans écraser d'autres changements et vérifier le fonctionnement par HTTP. Il peut maintenant distinguer les rôles SIT, UAT et production simulée, puis isoler plusieurs instances avec leurs propres ports, projets et volumes.

**Si le support 02 n'est pas acquis :** avant de lancer plusieurs instances, refaire le diagnostic du port occupé et du mauvais montage. Vérifier que l'apprenant sait identifier le conteneur responsable, expliquer pourquoi deux publications identiques échouent et confirmer qu'une restauration ciblée ne supprime pas les données. Ne pas poursuivre vers l'isolation multi-environnements tant que ces vérifications ne sont pas comprises.

**Passage au support 04 :** poursuivre lorsque les deux instances UAT et production simulée ont des ports et volumes distincts, que la configuration fusionnée a été contrôlée et qu'aucun secret n'a été ajouté au dépôt. Si ces preuves manquent, reprendre d'abord les commandes `docker compose config`, `docker ps` et `docker volume ls` du support 03.
