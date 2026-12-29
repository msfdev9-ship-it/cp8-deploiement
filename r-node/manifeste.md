# Manifeste R-NODE

## Origine

- Source: `docker/awesome-compose/nginx-nodejs-redis`
- Révision: `2fee7d3e736cd8a6576bdbc8ac8b85508b5f5959`
- Copie locale: `r-node/app/`

## Architecture

```text
navigateur
  |
  v
127.0.0.1:8281 -> nginx:80
  |
  +-> web1:5000
  +-> web2:5000
        |
        v
      redis:6379
```

Seul Nginx publie un port hôte. Redis, web1 et web2 restent sur le réseau Compose.

## Versions mesurées

| Composant | Déclaration | Mesure |
|---|---|---|
| Node.js | node:26-alpine | Node 26.15.1 dans les conteneurs |
| Express | ^4.22.3 | 4.22.3 dans package-lock |
| redis npm | 3.1.2 | 3.1.2 dans package-lock |
| Redis serveur | redis:alpine | redis-server démarré en laboratoire |
| Nginx | nginx:1.30-alpine | nginx 1.30-alpine mesuré dans l'image |

## Limites

Le compteur n'a aucun volume Redis; `down` réinitialise son contenu. Redis n'a pas de mot de passe dans l'exemple amont. Le healthcheck ne protège pas contre une panne Redis survenue après le démarrage.
