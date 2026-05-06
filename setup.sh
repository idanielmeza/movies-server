#!/bin/bash
# Crea estructura de directorios para el servidor de medios

set -e

echo "Creando estructura de directorios..."

mkdir -p config/{jellyfin,radarr,sonarr,prowlarr,qbittorrent,bazarr,jellyseerr}
mkdir -p data/media/{movies,shows}
mkdir -p data/torrents/{movies,shows,complete}

echo "Ajustando permisos..."
chmod -R 755 data config

echo "Estructura creada:"
find . -type d | sort

echo ""
echo "Siguiente paso: ajusta PUID y PGID en .env con:"
echo "  id -u   # → PUID"
echo "  id -g   # → PGID"
echo ""
echo "Luego levanta con:"
echo "  docker compose up -d"
