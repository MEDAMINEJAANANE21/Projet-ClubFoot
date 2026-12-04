#!/bin/bash
# Démarre l'API, attend qu'elle réponde, puis ouvre le port public avec nginx.
# Render garde les visiteurs en attente tant que le port n'est pas ouvert :
# ils n'arrivent donc jamais sur un site dont l'API ne répond pas encore.
set -euo pipefail

PORT="${PORT:-10000}"
export PORT

java $JAVA_OPTS -jar /app/app.jar &
api_pid=$!

until (echo > /dev/tcp/127.0.0.1/8095) 2>/dev/null; do
    if ! kill -0 "$api_pid" 2>/dev/null; then
        echo "L'API s'est arrêtée au démarrage." >&2
        exit 1
    fi
    sleep 1
done

envsubst '${PORT}' < /app/nginx.conf.template > /etc/nginx/conf.d/clubfoot.conf
nginx -g 'daemon off;' &

# Le conteneur s'arrête dès que l'un des deux processus s'arrête : Render le relance.
wait -n
exit 1
