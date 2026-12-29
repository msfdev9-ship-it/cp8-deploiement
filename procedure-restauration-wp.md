# Procédure de sauvegarde et restauration WordPress

## Périmètre et cibles

Cette procédure concerne uniquement les sites locaux de R-WP, sur la copie assainie `~/cp8/cp8-deploiement/r-wp/compose.yaml` et sa surcharge `~/cp8/cp8-deploiement/r-wp/compose.override.yaml`. Les mots de passe proviennent exclusivement de `r-wp/.env.secrets`, interdit au suivi Git.

| Cible | Projet | Base | Fichiers | URL |
|---|---|---|---|---|
| Recette | `wp-uat` | `wp-uat_db_data` | `wp-uat_wordpress_data` | `http://localhost:8082` |
| Production simulée | `wp-prod` | `wp-prod_db_data` | `wp-prod_wordpress_data` | `http://localhost:8083` |

La production est une simulation sur le même poste, pas une production réelle. Les sites restent arrêtés en fin de séance ; les volumes et archives sont conservés. Ne jamais utiliser `down -v`.

## Préconditions et protection des secrets

- Vérifier `git status`, les ports 8082/8083, les projets, conteneurs et volumes avant d'agir.
- Vérifier que les deux sites attendus sont installés, utilisent les paramètres DB communs du Compose d'exemple et sont accessibles. Si une personnalisation, une différence DB ou un échec de démarrage apparaît, arrêter et demander au formateur une variante adaptée.
- Garder toute sauvegarde sous `~/cp8/sauvegardes-wp/`, hors du dépôt public. Les dossiers sont privés (mode 700) et les fichiers en mode 600. Une archive contient `wp-config.php`, la base, des comptes et des mots de passe hachés : gzip n'est pas un chiffrement.
- Le `.gitignore` de la racine exclut `sauvegardes/`, `sauvegardes-wp/`, `*.sql.gz` et `*.tar.gz`; ne pas ajouter `*.sql`, car les migrations SQL doivent rester versionnables. Vérifier les fichiers préparés avant tout commit.
- Le mot de passe DB est saisi dans une session privée, exporté uniquement pour WP-CLI et le script, puis retiré avec `unset`. Ne pas le placer dans un fichier suivi, une commande littérale, le journal ou une capture.

Depuis la racine de R-DEP, les fonctions de la séance sont :

```bash
set -o pipefail
cwp() {
    if [[ $# -lt 2 ]]; then
        printf '%s\n' 'Usage : cwp uat|prod commande [arguments]' >&2
        return 2
    fi
    local TARGET="$1"
    shift
    case "$TARGET" in
        uat|prod) ;;
        *) printf '%s\n' 'Cible refusee.' >&2; return 2 ;;
    esac
    unset HTTP_PORT APP_ENV WP_DEBUG WP_DB_PASSWORD WP_DB_ROOT_PASSWORD
    docker compose -p "wp-$TARGET" \
        --env-file "$HOME/cp8/cp8-deploiement/r-wp/.env.$TARGET" \
        --env-file "$HOME/cp8/cp8-deploiement/r-wp/.env.secrets" \
        -f "$HOME/cp8/cp8-deploiement/r-wp/compose.yaml" \
        -f "$HOME/cp8/cp8-deploiement/r-wp/compose.override.yaml" "$@"
}
wpcli() {
    if [[ $# -lt 2 ]]; then
        printf '%s\n' 'Usage : wpcli uat|prod commande-wp [arguments]' >&2
        return 2
    fi
    local TARGET="$1"
    shift
    cwp "$TARGET" run --rm -T --no-deps cli "$@"
}
```

L'image `wordpress:cli` contient WP-CLI mais pas le site. Le profil `outils`, `volumes_from: wordpress`, `user: "33:33"` et `HOME=/tmp` lui donnent accès au site arrêté sans démarrer de dépendance. Le Compose d'exemple utilise MariaDB `11.8` avec une option héritée ; ne la modifiez pas pour forcer le démarrage. Si elle bloque, consignez le blocage et demandez une décision au formateur.

## Créer le contenu fictif en recette

Dans UAT seulement, publier l'article `CP8 – Recette lot 7`, importer le PNG fictif et lui attribuer le texte alternatif `Média de démonstration CP8, lot 7`. Relever les URL réellement produites et vérifier que le site de production ne contient pas l'article. Un enregistrement `attachment` en base ne prouve pas que le fichier existe ; vérifier aussi le fichier du volume et son chargement HTTP.

Ne remplacez jamais l'image par une photo de personne ou un document réel. Si le fichier prévu manque, signalez-le et utilisez seulement un visuel fictif explicitement documenté.

## Sauvegarder les deux états avant de changer un montage

Arrêter uniquement les serveurs WordPress, garder les bases démarrées et s'assurer qu'aucun autre écrivain n'agit. Le script refuse si `wordpress` tourne ou si `db` est arrêté ; il ne peut pas empêcher un autre outil d'écrire.

```bash
cwp uat stop wordpress
cwp prod stop wordpress
./scripts/backup-wp.sh uat
./scripts/backup-wp.sh prod
SNAPSHOT="$(date +%F)"
UAT_BACKUP="$HOME/cp8/sauvegardes-wp/uat/$SNAPSHOT"
PROD_BACKUP="$HOME/cp8/sauvegardes-wp/prod/$SNAPSHOT"
cat "$UAT_BACKUP/TERMINE"
cat "$PROD_BACKUP/TERMINE"
gzip -t "$UAT_BACKUP/database.sql.gz" "$UAT_BACKUP/wordpress.tar.gz"
gzip -t "$PROD_BACKUP/database.sql.gz" "$PROD_BACKUP/wordpress.tar.gz"
tar -tzf "$UAT_BACKUP/wordpress.tar.gz" >/dev/null
tar -tzf "$PROD_BACKUP/wordpress.tar.gz" >/dev/null
```

Le script exporte `wp db export - --add-drop-table --quiet` vers `database.sql.gz` et tous les fichiers de `/var/www/html` vers `wordpress.tar.gz`. Il contrôle la non-vacuité et les archives avant de créer `TERMINE`. Il refuse une destination déjà présente pour la cible et la date : ne supprimez pas une sauvegarde pour contourner ce refus. Une exécution partielle peut laisser un dossier sans marqueur ; arrêtez-vous et diagnostiquez sans écraser.

`gzip -t` prouve uniquement que le flux gzip se décompresse. `tar -tzf` vérifie la structure de l'archive ; aucune des deux commandes ne prouve seule la restauration applicative.

## Ajouter un volume de fichiers sans masquer l'ancien site

Après contrôle des deux marqueurs, conserver une copie privée de la surcharge transitoire :

```bash
cp r-wp/compose.override.yaml "$HOME/cp8/sauvegardes-wp/compose-lot3-avec-cli.yaml"
```

La surcharge finale déclare `wordpress_data:/var/www/html` et `volumes: wordpress_data:` ; le nom du projet rend les volumes UAT et production distincts. Vérifier la configuration avant toute action :

```bash
cwp uat config --quiet
cwp prod config --quiet
cwp uat up -d wordpress db
cwp prod up -d wordpress db
cwp uat stop wordpress
cwp prod stop wordpress
```

Seulement après les deux arrêts, extraire chaque archive de fichiers dans son propre nouveau volume. L'extraction ponctuelle utilise UID 0 pour restituer les propriétaires ; le serveur et WP-CLI ne tournent pas en root.

```bash
cwp uat run --rm -T --no-deps --user 0:0 --entrypoint tar cli -xzf - -C /var/www/html < "$UAT_BACKUP/wordpress.tar.gz"
cwp prod run --rm -T --no-deps --user 0:0 --entrypoint tar cli -xzf - -C /var/www/html < "$PROD_BACKUP/wordpress.tar.gz"
cwp uat start wordpress
cwp prod start wordpress
```

Les bases ne sont pas réimportées lors de cette migration de montage. Vérifier les deux sites, les pièces jointes WP-CLI et le chargement des fichiers média avant de poursuivre. L'extraction superpose les fichiers : elle ne supprime pas un fichier supplémentaire déjà présent dans la cible.

## Restaurer UAT en production simulée et remplacer les URL

La sauvegarde antérieure de production doit rester intacte. Arrêter `wp-prod/wordpress`, garder `wp-prod/db` en marche et vérifier encore les deux marqueurs. Ne jamais mélanger `UAT_BACKUP` et `PROD_BACKUP`.

```bash
cwp prod stop wordpress
gzip -t "$UAT_BACKUP/database.sql.gz" "$UAT_BACKUP/wordpress.tar.gz"
cat "$PROD_BACKUP/TERMINE"
gzip -dc "$UAT_BACKUP/database.sql.gz" | wpcli prod db import -
```

Contrôler immédiatement le code de l'import. En cas d'erreur, interrompre la suite, garder le serveur arrêté et conserver les deux sauvegardes. Après réussite, extraire uniquement l'archive UAT dans les fichiers de production :

```bash
cwp prod run --rm -T --no-deps --user 0:0 --entrypoint tar cli -xzf - -C /var/www/html < "$UAT_BACKUP/wordpress.tar.gz"
wpcli prod search-replace 'http://localhost:8082' 'http://localhost:8083' --all-tables-with-prefix --skip-columns=guid --dry-run
```

Lire le rapport : il doit viser la base `wp-prod`, l'origine UAT et l'origine de production simulée attendues. Seulement après cet examen, appliquer le remplacement :

```bash
wpcli prod search-replace 'http://localhost:8082' 'http://localhost:8083' --all-tables-with-prefix --skip-columns=guid
wpcli prod post list --fields=ID,post_title,post_status
wpcli prod start wordpress
```

Ne remplacez pas le SQL par substitution textuelle : WP-CLI préserve les données sérialisées. Les GUID sont volontairement exclus et peuvent encore contenir l'ancienne origine ; ils ne sont pas la preuve de l'URL réellement affichée.

## Vérifier la reprise et publier après restauration

À `http://localhost:8083`, vérifier l'article, l'image, la bibliothèque de médias, les URL servies, et l'accès à `/wp-admin/`. Utiliser les identifiants connus localement ; ne pas les inscrire au journal. Publier ensuite `CP8 – Publication après restauration`, l'ouvrir comme visiteur déconnecté et confirmer qu'il est absent de UAT. HTTP 200 seul ne prouve pas qu'une publication est possible.

Contrôles complémentaires :

```bash
wpcli prod post list --fields=ID,post_title,post_status
wpcli prod post list --post_type=attachment --fields=ID,post_title,post_status
curl -i http://localhost:8083/
```

## Retour arrière et fermeture

L'import et l'extraction ne sont pas atomiques. En cas d'échec après le remplacement de la production, garder son serveur arrêté, puis restaurer **les deux** éléments de la sauvegarde PROD pré-migration :

```bash
cwp prod stop wordpress
gzip -dc "$PROD_BACKUP/database.sql.gz" | wpcli prod db import -
cwp prod run --rm -T --no-deps --user 0:0 --entrypoint tar cli -xzf - -C /var/www/html < "$PROD_BACKUP/wordpress.tar.gz"
cwp prod start wordpress
```

Cette restauration remet la base et superpose les fichiers sauvegardés ; elle ne purge pas des fichiers supplémentaires. Une ancienne image Docker ne restaure ni une base ni un volume.

Quand toutes les vérifications sont terminées :

```bash
cwp uat down
cwp prod down
docker ps -a
docker volume ls
```

`down` retire les conteneurs et réseaux, mais conserve les volumes nommés et anonymes. Ne supprimez ni volumes ni archives nécessaires au retour arrière.

## Limites constatées sur l'hôte de validation

Au départ, les conteneurs WordPress n'existaient plus alors que les bases nommées et six volumes anonymes étaient présents. Les volumes anonymes ont été inspectés en lecture seule ; ils contenaient le cœur WordPress mais aucun dossier d'uploads. Ils ont tous été conservés. La relance a recréé des conteneurs et des volumes anonymes temporaires ; les archives ont été faites avant l'ajout des volumes nommés.

Le PNG annoncé dans le support n'était ni dans les téléchargements ni incorporé au PDF. Pour la reproduction, un visuel géométrique fictif local a servi de substitut ; le support diffusé doit fournir son PNG. L'authentification interactive à wp-admin n'a pas été validée, car le mot de passe administrateur antérieur n'était pas conservé. La publication après reprise a été créée avec WP-CLI sous l'administrateur existant et vérifiée comme visiteur HTTP.
