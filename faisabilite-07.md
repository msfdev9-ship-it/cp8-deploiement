# Faisabilité du support 07

Date : 28/12/2026

## État initial et prérequis

**Statut : faisable avec adaptations.** Les bases `wp-uat_db_data` et `wp-prod_db_data` existaient, les ports 8082/8083 étaient libres et les paramètres Compose communs. En revanche, aucun conteneur WordPress n'était présent, contrairement à l'état attendu où les sites arrêtés restent redémarrables. Six volumes anonymes existaient sans étiquette de projet ; leur inspection en lecture seule a trouvé le cœur WordPress et aucun dossier d'uploads. Aucun volume n'a été supprimé. Les sites ont été relancés depuis leurs bases nommées ; deux nouveaux volumes anonymes temporaires ont été conservés eux aussi.

Le PDF annonce un PNG joint, mais aucun PNG n'était dans les téléchargements et le PDF n'incluait pas de pièce jointe. Un PNG géométrique fictif a été généré localement comme substitut. L'absence de l'asset est un manque du support diffusé.

## Contenu, script et sauvegardes

**Statut : faisable.** UAT contenait initialement « Article de recette 01 » (ID 4) et production n'en contenait aucune copie. Un article fictif « CP8 – Recette lot 7 » (ID 6) et son média (ID 7) ont été ajoutés en UAT ; l'image et le texte alternatif étaient visibles. Les URL observées étaient `http://localhost:8082/?p=6` et `http://localhost:8082/wp-content/uploads/2026/12/lot7-media-source.png`.

`scripts/backup-wp.sh` refuse mot de passe absent, argument incorrect, mauvais répertoire, serveur WordPress actif, base arrêtée et destination existante. Les deux appels nominaux ont créé des archives privées sous `/home/alex/cp8/sauvegardes-wp/{uat,prod}/2026-12-28/`, avec `TERMINE`, SQL et fichiers. `gzip -t` et `tar -tzf` ont réussi ; les archives avaient les permissions 600. Un nouvel appel UAT le même jour a rendu le code 3 sans modifier le SQL. Aucun mot de passe n'a été journalisé ou versionné.

## Volumes, restauration et publication

**Statut : faisable.** Après les deux sauvegardes, les volumes fichiers distincts `wp-uat_wordpress_data` et `wp-prod_wordpress_data` ont été créés puis remplis depuis les archives respectives. La base PROD a ensuite été sauvegardée, remplacée par l'export UAT et les fichiers UAT ; aucun import n'a touché la base UAT.

Le dry-run WP-CLI a annoncé 7 remplacements (2 dans `wp_options.option_value`, 4 dans `wp_posts.post_content`, 1 dans `wp_users.user_url`). Après inspection, l'application a réussi ; un second dry-run a indiqué 0 remplacement. Les GUID ont été exclus. UAT conservait son origine 8082 ; la production utilisait 8083. Le post et le média ont répondu 200 en UAT et production ; le PNG servait bien `image/png` depuis chaque port. Un nouvel article publié (ID 9) était visible comme visiteur sur `http://localhost:8083/?p=9` et absent de UAT.

`/wp-admin/` redirigeait vers le formulaire de connexion et celui-ci répondait 200. Le mot de passe administrateur créé antérieurement n'étant pas conservé, la connexion interactive n'a pas été testée ; la publication a été faite via WP-CLI comme l'administrateur existant (ID 1), sans exposer d'identifiant.

## Arrêt et conclusion

**Faisabilité technique : démontrée avec adaptations et limites.** UAT et production ont été arrêtés avec `down`, sans `-v`. Les volumes DB, les deux nouveaux volumes fichiers et les huit volumes anonymes sont conservés ; aucun conteneur ne reste actif. La limitation principale du support diffusé est le PNG annoncé mais absent. La reproduction n'a pas validé l'authentification graphique faute du mot de passe déjà choisi ; la publication CLI et sa visibilité publique ont, elles, été vérifiées. ShellCheck n'est pas installé ; `bash -n` du script a réussi.
