# Faisabilité du support 10

## Résultat global

**Faisable avec le support uniquement, avec les adaptations locales explicitées ci-dessous.**

## Exercice par exercice

| Exercice | Faisabilité | Preuve ou limite |
|---|---|---|
| Cadrage et démarrage R-FIL | Faisable | SIT redémarré sans supprimer `r-fil-sit_db_data` |
| Classement OWASP | Faisable | Injection, mauvaise configuration et chaîne d'approvisionnement sont séparées |
| Démonstration locale | Faisable | Injection démontrée avec une valeur locale; aucun service externe sollicité |
| Test rouge puis vert | Faisable | Rouge avant correction, vert après PDO |
| Externalisation R-WP | Faisable | Copie locale, variables obligatoires et fichier secret privé ignoré |
| Sauvegarde UAT | Faisable | Archives gzip/tar vérifiées et marqueur conservé hors dépôt |
| Audit R-NODE | Faisable après installation de npm | npm absent au départ; installé après accord, aucun `npm install` ni `npm audit fix` |
| Historique Git | Faisable | Recherche en lecture seule limitée aux chemins R-WP |
| Arrêt des cibles | Faisable | `down` sans `-v`; volumes et archives conservés |

## Informations manquantes ou limites

- Aucun mot de passe administrateur WordPress historique n'était consigné; l'installation graphique n'est pas nécessaire pour la sauvegarde.
- Le fichier privé doit reprendre les valeurs déjà utilisées par les volumes initialisés; changer les variables sans changer les comptes peut empêcher WordPress de retrouver sa base.
- L'installation npm était absente, donc elle devait être autorisée séparément.
- `npm audit` prouve seulement le résultat signalé par l'outil à la date d'exécution.
- Redis publié n'est pas une vulnérabilité démontrée; seule son exposition Compose est constatée.
